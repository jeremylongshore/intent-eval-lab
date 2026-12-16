"""Regression lock: the watcher's semantic gates must report a non-zero exit, not die on it.

WHAT HAPPENED
-------------
`spec-drift-watch.yml` runs two field-level gates, the `projection` and `freshness`
steps. Each ran its checker as a bare command and read the result on the next line:

    python3 scripts/projection-freshness.py > /tmp/freshness-report.txt 2>&1
    rc=$?

GitHub Actions runs a `shell: bash` step as `bash --noprofile --norc -eo pipefail`.
The script's own `set -uo pipefail` does not switch `-e` off, so on exit 1 (drift) or
exit 2 (inoperable) the step stopped on the checker line. It never printed the
report, never reached the `case`, and never wrote `drift=` or `error=`. Both steps
carry `continue-on-error: true`, and the step that turns those outputs into a red
run tests them for the string 'true'. Empty outputs matched nothing, so the run
went green exactly when the gate had something to say.

Seen in the wild: run 49734207333 (workflow_dispatch) logged
"Process completed with exit code 2" in the freshness step and concluded success.

A second defect compounded it: the step that restores the bot branch's unmerged
captures ran on every event, so a pull request was judged against captures it did
not carry. The workflow's own comments say a PR compares committed files.

WHY THE TEST IS SHAPED THIS WAY
-------------------------------
The existing workflow tests run a step with `bash -c`, which has no `-e`, so they
could not see this. These tests run the step's script the way the runner does,
with a stub `python3` first on PATH that exits with a chosen code, and read the
outputs file the step wrote. Offline. No checker is executed.
"""

from __future__ import annotations

import os
import subprocess
from pathlib import Path

import pytest

yaml = pytest.importorskip("yaml")

REPO_ROOT = Path(__file__).resolve().parents[2]
WORKFLOW = REPO_ROOT / ".github" / "workflows" / "spec-drift-watch.yml"

# What the runner executes for `shell: bash` (GitHub Actions workflow syntax,
# jobs.<job_id>.steps[*].shell): `bash --noprofile --norc -eo pipefail {0}`.
ACTIONS_BASH = ["bash", "--noprofile", "--norc", "-eo", "pipefail"]

# step id -> the checker invocation whose exit code the step must classify.
GATES = {
    "projection": "spec-projection-diff.py --check",
    "freshness": "projection-freshness.py",
}

STUB = """#!/bin/bash
# Stand-in for python3: exit GATE_RC for the gate under test, 0 for anything else.
if [[ "$*" == *"${GATE_MATCH}" ]]; then
  echo "stub report for: $*"
  exit "${GATE_RC}"
fi
exit 0
"""


def _steps() -> list[dict]:
    return yaml.safe_load(WORKFLOW.read_text())["jobs"]["spec-drift-check"]["steps"]


def _step(step_id: str) -> dict:
    return next(s for s in _steps() if s.get("id") == step_id)


def _run_gate(step_id: str, rc: int, tmp_path: Path) -> tuple[subprocess.CompletedProcess, dict[str, str]]:
    step = _step(step_id)
    assert step.get("shell") == "bash", "the runner flags below only describe `shell: bash`"
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    stub = bin_dir / "python3"
    stub.write_text(STUB)
    stub.chmod(0o755)
    script = tmp_path / "step.sh"
    script.write_text(step["run"])
    outputs = tmp_path / "outputs"
    outputs.touch()
    env = {
        **os.environ,
        "PATH": str(bin_dir) + os.pathsep + os.environ["PATH"],
        "GATE_MATCH": GATES[step_id],
        "GATE_RC": str(rc),
        "GITHUB_OUTPUT": str(outputs),
    }
    run = subprocess.run([*ACTIONS_BASH, str(script)], cwd=tmp_path, env=env, capture_output=True, text=True, timeout=30)
    pairs = dict(line.split("=", 1) for line in outputs.read_text().splitlines() if "=" in line)
    return run, pairs


@pytest.mark.parametrize("step_id", sorted(GATES))
@pytest.mark.parametrize(
    ("rc", "drift", "error"),
    [(0, "false", "false"), (1, "true", "false"), (2, "false", "true"), (3, "false", "true")],
    ids=["clean", "drift", "inoperable", "unexpected-exit"],
)
def test_gate_step_classifies_every_exit_code(step_id: str, rc: int, drift: str, error: str, tmp_path: Path) -> None:
    run, outputs = _run_gate(step_id, rc, tmp_path)
    # The step itself always completes: the verdict travels in its outputs, and a
    # later step fails the run on them. A step that dies here writes nothing.
    assert run.returncode == 0, run.stdout + run.stderr
    assert outputs.get("drift") == drift
    assert outputs.get("error") == error
    assert "stub report for:" in run.stdout, "the checker's report must reach the log on every exit code"
    assert ("could not run" in run.stdout) == (error == "true")


def test_stub_proves_the_runner_shell_stops_on_a_bare_failing_command(tmp_path: Path) -> None:
    """Guards the harness, not the workflow: if `ACTIONS_BASH` did not carry `-e`, the
    tests above would pass against the broken step too."""
    script = tmp_path / "bare.sh"
    script.write_text('set -uo pipefail\nfalse\nrc=$?\necho "reached rc=${rc}"\n')
    run = subprocess.run([*ACTIONS_BASH, str(script)], capture_output=True, text=True, timeout=30)
    assert run.returncode == 1 and "reached" not in run.stdout


def test_the_fail_step_reads_the_outputs_the_gates_write() -> None:
    """The gates above only matter if something turns `true` into a red run."""
    fail = next(s for s in _steps() if str(s.get("name", "")).startswith("Fail on projection"))
    condition = " ".join(str(fail["if"]).split())
    for needed in (
        "steps.projection.outputs.drift == 'true'",
        "steps.projection.outputs.error == 'true'",
        "steps.freshness.outputs.drift == 'true'",
        "steps.freshness.outputs.error == 'true'",
    ):
        assert needed in condition
    assert "exit 1" in fail["run"]
    for step_id in GATES:
        assert _step(step_id).get("continue-on-error") is True, "the verdict must reach the fail step, not stop the job early"


def test_bot_branch_captures_are_restored_only_on_capturing_runs() -> None:
    """A pull request or push compares the files that commit carries. Only the runs
    that capture (schedule, workflow_dispatch) start from the bot branch's bookkeeping."""
    restore = _step("restore_promo")
    condition = " ".join(str(restore.get("if", "")).split())
    assert condition == "github.event_name == 'schedule' || github.event_name == 'workflow_dispatch'"
    capture = _step("capture")
    assert " ".join(str(capture["if"]).split()) == condition, "restore and capture must run on the same events"
