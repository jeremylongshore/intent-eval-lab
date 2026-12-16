#!/usr/bin/env bash
# Fails when a lychee run verified too few links to count as a check.
#
# WHY: lychee exits 0 when it finds no broken link, and it also exits 0 when
# every link was excluded before it was looked at. The required `lychee` job
# passed in the second state: lychee.toml excluded "^file://", and --offline
# turns every relative link into a file:// URL, so the run reported 2,093 links
# excluded and 0 verified. A required gate must not count as passed
# when it evaluated nothing. This script reads the summary lychee wrote and
# fails unless the number of links it actually verified is at or above a floor.
#
# It reads the Markdown report (`--format markdown`), the same file the lychee
# action writes to lychee/out.md, so the count it judges is the count from the
# gating run itself, not from a second run with its own arguments.
#
# FAIL-CLOSED: a missing report, a report with no readable summary row, or a
# row that appears more than once all fail. A lychee release that changes the
# report layout therefore breaks this check loudly instead of disabling it.
#
# THE FLOOR: MIN_VERIFIED_DEFAULT below. On the day this was added the corpus
# held 380 verified relative links. The floor sits under that so ordinary edits
# do not trip it, and far enough above zero that a config change which silently
# drops most of the corpus does. Lower it only in a reviewed change that says
# which links went away and why.
#
# Usage:
#   scripts/lychee-floor.sh <report.md> [min-verified]
#   scripts/lychee-floor.sh --self-test
#
# Local run, same arguments as the workflow:
#   lychee --offline --config lychee.toml --format markdown \
#     --output /tmp/lychee-out.md "**/*.md"
#   scripts/lychee-floor.sh /tmp/lychee-out.md
#
# Exit codes: 0 floor met; 1 floor not met or report unreadable; 2 usage error.

set -euo pipefail

MIN_VERIFIED_DEFAULT=300

# Print the integer in the summary-table row whose label contains $2, read from
# report $1. Returns 1 unless exactly one such row exists.
summary_count() {
  local report="$1" label="$2" rows
  rows="$(grep -E "^\|[^|]*${label}[^|]*\|[[:space:]]*[0-9]+[[:space:]]*\|[[:space:]]*$" "${report}" || true)"
  if [[ -z "${rows}" ]] || [[ "$(printf '%s\n' "${rows}" | wc -l | tr -d ' ')" != "1" ]]; then
    return 1
  fi
  printf '%s\n' "${rows}" | awk -F'|' '{ gsub(/[^0-9]/, "", $3); print $3 }'
}

check_report() {
  local report="$1" floor="$2" verified total excluded

  if [[ ! "${floor}" =~ ^[0-9]+$ ]] || [[ "${floor}" -lt 1 ]]; then
    echo "lychee-floor: the floor must be a positive integer, got '${floor}'." >&2
    return 2
  fi
  if [[ ! -f "${report}" ]]; then
    echo "lychee-floor: FAIL — report not found: ${report}" >&2
    echo "lychee did not write a summary, so nothing shows that any link was verified." >&2
    return 1
  fi
  if ! verified="$(summary_count "${report}" "Successful")"; then
    echo "lychee-floor: FAIL — no single 'Successful' row in ${report}." >&2
    echo "The report layout is not the one this check reads. Treating that as unverified." >&2
    return 1
  fi
  total="$(summary_count "${report}" "Total" || echo "unknown")"
  excluded="$(summary_count "${report}" "Excluded" || echo "unknown")"

  if [[ "${verified}" -lt "${floor}" ]]; then
    echo "lychee-floor: FAIL — lychee verified ${verified} links; the floor is ${floor}." >&2
    echo "Found ${total}, excluded ${excluded}." >&2
    if [[ "${verified}" -eq 0 ]]; then
      echo "Zero links were verified: an exclude in lychee.toml is swallowing the corpus." >&2
    fi
    echo "Check the exclude and exclude_path entries in lychee.toml before changing the floor." >&2
    return 1
  fi

  echo "lychee-floor: OK — ${verified} links verified (floor ${floor}); found ${total}, excluded ${excluded}."
}

# Writes a report shaped like lychee's Markdown summary. Args: total, successful,
# excluded.
write_fixture() {
  cat <<EOF
# Summary

| Status         | Count |
|----------------|-------|
| 🔍 Total       | $1  |
| 🔗 Unique      | $1  |
| ✅ Successful  | $2   |
| ⏳ Timeouts    | 0     |
| 🔀 Redirected  | 0     |
| 👻 Excluded    | $3  |
| ❓ Unknown     | 0     |
| 🚫 Errors      | 0     |
| ⛔ Unsupported | 0     |
EOF
}

self_test() {
  local tmp failures=0 rc
  tmp="$(mktemp -d)"

  # expect <want-exit-code> <case name> <report> <floor>
  expect() {
    local want="$1" name="$2" report="$3" floor="$4"
    rc=0
    check_report "${report}" "${floor}" >/dev/null 2>&1 || rc=$?
    if [[ "${rc}" -eq "${want}" ]]; then
      echo "  ok   ${name} (exit ${rc})"
    else
      echo "  FAIL ${name}: want exit ${want}, got ${rc}"
      failures=$((failures + 1))
    fi
  }

  write_fixture 2093 0 2093 > "${tmp}/all-excluded.md"
  write_fixture 2093 299 1794 > "${tmp}/below.md"
  write_fixture 2093 300 1793 > "${tmp}/at.md"
  write_fixture 2093 380 1713 > "${tmp}/above.md"
  : > "${tmp}/empty.md"
  echo "lychee wrote prose here and no table" > "${tmp}/no-table.md"
  { write_fixture 10 400 0; write_fixture 10 400 0; } > "${tmp}/twice.md"

  echo "lychee-floor self-test:"
  expect 1 "every link excluded, none verified" "${tmp}/all-excluded.md" 300
  expect 1 "one below the floor" "${tmp}/below.md" 300
  expect 0 "exactly at the floor" "${tmp}/at.md" 300
  expect 0 "above the floor" "${tmp}/above.md" 300
  expect 1 "empty report" "${tmp}/empty.md" 300
  expect 1 "report with no summary table" "${tmp}/no-table.md" 300
  expect 1 "summary row repeated" "${tmp}/twice.md" 300
  expect 1 "report file missing" "${tmp}/absent.md" 300
  expect 2 "floor of zero refused" "${tmp}/above.md" 0
  expect 2 "non-numeric floor refused" "${tmp}/above.md" many

  rm -rf "${tmp}"
  if [[ "${failures}" -ne 0 ]]; then
    echo "lychee-floor self-test: ${failures} case(s) failed." >&2
    return 1
  fi
  echo "lychee-floor self-test: all cases passed."
}

case "${1:-}" in
  --self-test)
    self_test
    ;;
  "" | -h | --help)
    sed -n '2,36p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    [[ -n "${1:-}" ]] || exit 2
    ;;
  *)
    check_report "$1" "${2:-${MIN_VERIFIED_DEFAULT}}"
    ;;
esac
