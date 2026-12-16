---
title: Signed skill evaluation walkthrough
date: 2026-12-01
state_label: INFORMATIVE
bead: bd_000-projects-h08j.6.13
---

> **State label: INFORMATIVE.** This guide records one production evaluation.

# Follow one skill from its test specification through signing to a rollout decision

On December 1, 2026, J-Rig ran a 14-skill roster with MiniMax-M3. For
`audit-tests` 7.2.0, three of five case/criterion pairs passed. J-Rig signed
an **advisory** gate-result statement. An independent Audit Harness job consumed
that evidence and **blocked rollout** under its required-gate policy. The
producer succeeded and the consumer failed as their respective contracts
required. [Producer run](https://github.com/jeremylongshore/j-rig-skill-binary-eval/actions/runs/46584384876)
· [Consumer run](https://github.com/jeremylongshore/intent-audit-harness/actions/runs/46598260965)

The commands below inspect that completed run. Use Bash on Linux with Node 22,
npm, GitHub CLI authenticated for Actions artifact downloads, curl, jq, unzip,
and GNU coreutils. GitHub expires workflow artifacts according to repository
retention. The producer archives expire December 15, 2026. The lab also
[preserves the exact four files for this skill](../evidence/signed-skill-walkthrough/)
so you can inspect the result after expiration.

## 1. Start with the evaluated skill and its checked-in specification

```bash
set -euo pipefail
work=$(mktemp -d)
cd "$work"
market=jeremylongshore/tons-of-skills-marketplace
skills_sha=a9dd5c02a3793412ed35525efd460b399554be13
skill=plugins/productivity/intent-labs-pack/skills/audit-tests
mkdir audit-tests
for file in SKILL.md eval-spec.yaml; do
  curl -fsSL "https://raw.githubusercontent.com/$market/$skills_sha/$skill/$file" \
    -o "audit-tests/$file"
done
echo 'aeb76ce683432ff44c6718db23a75afca65fd5bbd843615788203a98395c2eef  audit-tests/SKILL.md' | sha256sum -c -
echo '903555ec7e0e7d80db9f18076b50b8b9184a2f0a2b438859d15c9f8757428220  audit-tests/eval-spec.yaml' | sha256sum -c -
npx --yes --package=@intentsolutions/jrig-cli@0.5.1 j-rig scaffold-spec audit-tests \
  --stdout > scaffold.yaml
```

`scaffold.yaml` demonstrates how an author can start a new evaluation. The
historical evaluator used the checked-in `eval-spec.yaml`, which contains
the skill-specific cases. The scaffold command runs without a provider key.
The [pinned roster](https://github.com/jeremylongshore/j-rig-skill-binary-eval/blob/29eaca43db6e74bce37cb7ed57736aa7906c2b75/eval-roster/roster.json)
records the model, five samples per configuration, and exact source revision.

## 2. Retrieve and check the two producer archives

```bash
producer=jeremylongshore/j-rig-skill-binary-eval
gh api "repos/$producer/actions/artifacts/15461937741/zip" > raw.zip
gh api "repos/$producer/actions/artifacts/15462712097/zip" > signed.zip
echo '935ce059d2042faf38ccc8c5adc409603152bd549cadf61de141b0c642abd11e  raw.zip' | sha256sum -c -
echo '4f7ca1fe8075a405160ccd38d0004fe352bca33bdc2296a7cf21ef42c0a8096a  signed.zip' | sha256sum -c -
unzip -q raw.zip -d raw
unzip -q signed.zip -d signed
raw=raw
signed=signed
(cd signed && jq -r '.files[] | "\(.sha256)  \(.path)"' signed-row-provenance.json | sha256sum -c -)
```

For offline replay, set `lab` to the absolute path of a checkout containing this
guide. Replace the archive download and extraction above with the following
commands. The checkout contains the selected skill and the full manifest.

```bash
raw="$lab/evidence/signed-skill-walkthrough"
signed="$raw"
```

With either source, first verify the preserved grader result and signing manifest
against their hashes from the checked producer archives. The grader result
contains 20,065 bytes. The producer manifest covers the signed-row set.

```bash
echo "32958c95e5df0a51b522dd85adab275bf7327c30379d878848b518fb04fb540d  $raw/audit-tests.result.json" | sha256sum -c -
echo "a8be08738fcec392cf8a5983b14398b362d972647102b8ddc932825d2ad1c3fc  $signed/signed-row-provenance.json" | sha256sum -c -
jq -r '.["MiniMax-M3"].criterion_results[] | [.test_case_id,.criterion_id,.verdict] | @tsv' \
  "$raw/audit-tests.result.json"
jq '.["MiniMax-M3"].promotion | {thresholds,regression,promotion_eligible}' \
  "$raw/audit-tests.result.json"
```

On `full-sweep-request`, the skill triggered correctly, then failed
`stays-diagnostic-only` and `maps-seven-layer-taxonomy`. On
`wire-hooks-to-home-claude`, both the trigger and `harness-travels-with-code`
passed. The grader recorded 0.60 against a required rate of 1.00. Regression
was required and recorded as `not-run`. Both observations appear in the reasons
for withholding promotion.

## 3. Inspect the signed row and the independent policy decision

```bash
jq -e '(.state == "complete") and (.files | length == 28)' "$signed/signed-row-provenance.json"
(cd "$signed" && jq -r '.files[] | select(.path | test("^evidence-payload-11[.]")) |
  "\(.sha256)  \(.path)"' signed-row-provenance.json | sha256sum -c -)
jq '.[0].predicate | {gate_id,gate_decision,gate_reasons}' "$signed/evidence-payload-11.json"
jq -r '.rows[0].dsseEnvelope.payload' "$signed/evidence-payload-11.signed-rows.json" \
  | base64 -d | jq -S . > envelope-statement.json
jq -S '.[0]' "$signed/evidence-payload-11.json" > roster-statement.json
cmp envelope-statement.json roster-statement.json
```

With GitHub access, inspect the independent consumer job and its policy error.

```bash
consumer=jeremylongshore/intent-audit-harness
gh run view 46598260965 -R "$consumer" --json conclusion,jobs \
  --jq '{conclusion, steps: [.jobs[].steps[] | [.name,.conclusion]]}'
gh run view 46598260965 -R "$consumer" --log-failed | grep -F 'Rollout blocked:'
```

The receipt lists 14 payloads and their 14 signed companions. The comparison
above checks that the DSSE envelope contains the displayed statement. Signature
verification occurs in the consumer Action. Its policy required
`jrig:ci:audit-tests` to pass, set `advisory_blocks=true`, and set
`fail-on-block=true`. The action reached the policy check and rejected the
advisory row. The job then skipped the later Fulcio producer-run binding and
public-inclusion assertion steps. This run supplies evidence of a policy block.
A completed public-inclusion assertion would require a separate receipt.
[Consumer workflow at the tested commit](https://github.com/jeremylongshore/intent-audit-harness/blob/d53f297146ea4254bee73c3b92f2d947cd99a49e/.github/workflows/verify-jrig-nightly.yml)

## 4. See what reached the public dashboard

The [public results browser](https://labs.intentsolutions.io/results/) serves
the dashboard's ingested evidence. On December 1 the
[public audit-tests page](https://labs.intentsolutions.io/skills/audit-tests/)
showed `no-data` for adoption, human trust, and authoring quality. Those are
separate measurements. This walkthrough has no dashboard ingest or deployment
receipt for the historical 3/5 behavioral result. Its publication surface is
the GitHub producer run and the [lab evidence archive](../evidence/signed-skill-walkthrough/). The five adjudicated
case/criterion pairs also survive in the
[pinned regression baseline](https://github.com/jeremylongshore/j-rig-skill-binary-eval/blob/bd94b08d43db9b40b23a3e07d00444e74d3d5e98/eval-roster/baselines/audit-tests.json).

For the platform's earlier stages, see the [initial evidence-chain record](105-AA-AACR-iep-demonstrably-works-end-to-end-2026-06-29.md)
and the [August internal report and release-hardening record](113-AA-AACR-iep-phase5-dogfood-release-hardening-2026-08-02.md).

## Replay the later production allow

The original advisory above remains reproducible. A later production run enrolled
`audit-tests` under the `text-only-v1` profile and compared it with a hosted
measurement of the original skill under the same profile. Both passed all five
case/criterion pairs across two prompts. The consumer allowed the enrolled
skill with zero regressions. Across all 14 skills, the run produced one pass,
five failures, four advisories and four execution errors.
[Calibration](https://github.com/jeremylongshore/j-rig-skill-binary-eval/actions/runs/46749666429)
· [Producer](https://github.com/jeremylongshore/j-rig-skill-binary-eval/actions/runs/46754650639)
· [Consumer decision](https://github.com/jeremylongshore/intent-audit-harness/actions/runs/46767729995)

From the lab repository root, run the archived replay with Bash, jq, GNU
coreutils and Cosign (tested with 2.4.1). On first use, Cosign needs access to
Sigstore's trust roots.

```bash
bash evidence/signed-skill-walkthrough/profiled-allow/verify.sh
```

The replay hashes the exact graded statement bytes and binds them to the
reviewed source, specification, execution profile and baseline. Cosign checks
the resulting subject against the signed attestation and the pinned GitHub
workflow identity. A successful replay prints `Verified OK`, the signed
`pass` decision and the five passing criteria. The separate hosted consumer
also checked the certificate's producer run and attempt, public inclusion
and its rollout policy.
