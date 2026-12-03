#!/bin/bash
# shellcheck disable=SC2329,SC2034,SC2154 # stubs and globals for the tour functions eval loads
# The audit chapter's summary and rows must match what this run sent.
# Loads run_audit and build_audit from the tour with the outside world stubbed:
# curl answers from a script, and the box's audit is a fake that records what
# curl sent, newest first, like `discobox-access audit`.
set -u
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
tour=$here/../.discobox/scripts/pre-harness
work=$(mktemp -d); trap 'rm -rf -- "$work"' EXIT
fails=0

eval "$(sed -n '/^run_audit() {/,/^}/p; /^build_audit() {/,/^}/p' "$tour")"
render() { :; } ; sleep() { :; } ; gap() { :; } ; next_button() { :; }
para() { RAW+=("p $1"); } ; code() { RAW+=("c $1"); }
stat() { RAW+=("g $3 $4"); } ; button() { :; }
GOLD='' GREEN='' ERR='' MUTED='' R='' sel=0

# curl: CURL_DROP=<n> makes the n-th call this run answer 000 in the box.
# The egress still records it unless EGRESS_DROP=<n> says it never got there.
curl() {
  local url=${*: -1} n
  n=$(( $(cat "$work/n" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$work/n"
  local method=GET; [[ " $* " == *' -d '* ]] && method=POST
  [[ ${EGRESS_DROP-} == "$n" ]] || echo "2026-12-01T00:00:0${n}Z  200  $method $url  (5ms)" >> "$work/audit"
  if [[ ${CURL_DROP-} == "$n" ]]; then printf 000; return 28; fi
  printf 200
}
discobox-access() { tac "$work/audit"; }

run() { rm -f "$work/n"; RAW=(); audit_state=none; run_audit; build_audit; }
fail() { echo "FAIL: $*"; fails=$((fails + 1)); }

# 1. The report: every request got a response at the egress, but one curl in
#    the box gave up. The summary must not say a request got no answer.
CURL_DROP=3 EGRESS_DROP='' run
summary=$(printf '%s\n' "${RAW[@]}" | grep '^g ')
[[ $summary == *'got no answer'* ]] && fail "all 4 recorded with responses, summary says: ${summary#g }"

# 2. A request that never reached the egress this run: the rows must be this
#    run's only, not filled up with an earlier run's.
CURL_DROP=4 EGRESS_DROP=4 run
(( ${#audit_rec[@]} == 3 )) || fail "3 requests recorded this run, ${#audit_rec[@]} rows listed: $(printf '[%s] ' "${audit_rec[@]}")"

# 3. Case 1's summary says where the response went missing: in the box.
CURL_DROP=3 EGRESS_DROP='' run
summary=$(printf '%s\n' "${RAW[@]}" | grep '^g ')
[[ $summary == *'1 of 4 got no response in the box'*'recorded 4 of 4'* ]] ||
  fail "one curl gave up, all 4 recorded, summary says: ${summary#g }"

# 4. All four answered: success, this run's four rows in the order sent, and
#    the text counts them.
CURL_DROP='' EGRESS_DROP='' run
summary=$(printf '%s\n' "${RAW[@]}" | grep '^g ')
[[ $summary == *'sent 4 requests'* ]] || fail "all answered, summary says: ${summary#g }"
want='GET https://example.com/?tour= GET https://example.com/discobox-tour?tour= POST https://example.com/?tour= GET https://www.iana.org/help/example-domains?tour='
got=$(printf '%s\n' "${audit_rec[@]}" | sed 's/^[0-9]*  //; s/tour=[0-9]*$/tour=/' | tr '\n' ' ')
[[ $got == "$want " ]] || fail "rows not this run's four in order: $got"
printf '%s\n' "${RAW[@]}" | grep -q 'these four are near the top' || fail "text does not say four are listed"

# 5. Three recorded this run, after earlier runs filled the audit: the text
#    counts this run's three.
CURL_DROP=4 EGRESS_DROP=4 run
printf '%s\n' "${RAW[@]}" | grep -q 'these three are near the top' || fail "text does not say three are listed"

(( fails == 0 )) && echo PASS
exit $(( fails > 0 ))
