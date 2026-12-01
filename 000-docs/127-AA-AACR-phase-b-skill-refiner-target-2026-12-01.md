---
title: Phase B Skill Refiner demonstration target
date: 2026-12-01
state_label: INFORMATIVE
bead: bd_000-projects-jsy3.6
---

# Phase B Skill Refiner demonstration target

**Decision.** Use `/audit-tests` for the first end-to-end Skill Refiner
demonstration. Keep `/validate-skillmd` fixed as the deterministic package
validator during the experiment. This resolves the target choice left open in
the original plan and its revision. [Plan 025, sections 4 and 7](./025-PP-PLAN-skill-refiner-2026-05-26.md)
and [revised plan 027, section 7](./027-PP-PLAN-skill-refiner-snoopy-fluttering-comet-v4-2026-05-26.md).

**Why this skill.** An audit report can be scored on observable decisions. Does
it stay diagnostic, use the seven-layer taxonomy, and keep enforcement with the
repository? The original skill and its two reviewed test cases are available at
an immutable marketplace revision. J-Rig also produced a hosted prior for that
revision with five criterion judgments, five samples per judgment, a fixed
text-only execution profile and an attested grader identity. That makes the
starting conditions inspectable. Choosing the validator itself would make a
change to the demonstration subject harder to distinguish from a change to the
gate that inspects it. [Pinned audit-tests specification](https://github.com/jeremylongshore/claude-code-plugins-plus-skills/blob/a9dd5c02a3793412ed35525efd460b399554be13/plugins/productivity/intent-labs-pack/skills/audit-tests/eval-spec.yaml)
and [hosted calibration, attempt 1](https://github.com/jeremylongshore/j-rig-skill-binary-eval/actions/runs/46749666429/attempts/1).

**What the evidence supports.** The hosted original passed all five
case/criterion pairs. That calibration leaves no upward score range on those
five pairs. An earlier signed roster evaluation under different conditions
passed three of five and its consumer blocked rollout. Subtracting the two
scores would confound the evaluation settings with the skill change. The
earlier Phase A.0 evidence correction is a draft awaiting adjudication and
documents a related baseline comparability problem. [Signed roster walkthrough](./126-DR-GUID-signed-skill-evaluation-walkthrough-2026-12-01.md)
and [Phase A.0 evidence review](./124-AT-DECR-phase-a0-evidence-correction-2026-10-19.md).

**Handoff.** The demonstration owner should freeze an independent set of audit
cases, its acceptance criteria, the grader and the evaluation budget before
examining proposed edits. Retain the five calibrated pairs for regression
checks. Score the unchanged skill and the proposed revision under the same
settings, retain per-case outcomes, and report ties and regressions. A claim of
improvement requires a measured gain on the reserved cases and the plan's
shadow and promotion checks. The demonstration, its report and any production
rollout decision remain separate outcomes. [Plan 025, sections 9 and 10](./025-PP-PLAN-skill-refiner-2026-05-26.md).
