#!/usr/bin/env bash
# Replay the selected audit-tests row from J-Rig run 46754650639, attempt 1.
set -euo pipefail
cd "$(dirname "$0")"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

# This pins the envelope (including its certificate and log entry) to the
# reviewed run. Cosign independently verifies it against Sigstore's trust roots.
echo '3a8c4408df7de0ca83e509083badd5d7c912cde7b72a5ddb0b2bac33c62e79ab  evidence-payload-11.signed-rows.json' | sha256sum -c -
jq -e '.rows | select(length == 1) | .[0]' evidence-payload-11.signed-rows.json > "$scratch/bundle.json"
rich_digest=$(sha256sum audit-tests.statements.json | cut -d' ' -f1)
# Compact JSON with no trailing newline is the producer's v1 subject encoding.
jq -ncj --arg rich "sha256:$rich_digest" '[
  "jrig-nightly-profiled-input/v1",
  "83885385e4adb6eeec568f8ff7e009112201210d",
  "audit-tests",
  "sha256:903555ec7e0e7d80db9f18076b50b8b9184a2f0a2b438859d15c9f8757428220",
  "text-only-v1",
  "sha256:d3e6e3e8a9ca463c6108025dfe75f49ca240d899a3e8f17b4259f339b1ee205f",
  "sha256:d7e663a7b8bdc39be72bcb74a985b8ec40aad6adc5cf9a2e94e9bbe29b4ce9a3",
  $rich
]' > "$scratch/subject"

cosign verify-blob-attestation --new-bundle-format --bundle "$scratch/bundle.json" \
  --type 'https://evals.intentsolutions.io/gate-result/v1' \
  --certificate-identity 'https://github.com/jeremylongshore/j-rig-skill-binary-eval/.github/workflows/nightly-skill-evals.yml@refs/heads/main' \
  --certificate-oidc-issuer 'https://token.actions.githubusercontent.com' "$scratch/subject"

jq -er '.dsseEnvelope.payload' "$scratch/bundle.json" | base64 -d | jq -e '
  .predicate | select(.gate_id == "jrig:ci:audit-tests" and .gate_decision == "pass") | .gate_decision'
jq -e '.[0].predicate.metadata | select(.promotion_eligible and .regression.count == 0)
  | {passed: .thresholds.passed, criteria: .thresholds.total_criteria, regression: .regression.result}' audit-tests.statements.json
