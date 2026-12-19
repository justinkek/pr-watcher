#!/usr/bin/env bash

built="${PR_WATCHER_BUILT:?run this through tests/run-tests}"
hook="$built/claude/hooks/load-rules.sh"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT
export PR_WATCHER_HOME="$work/home"

pass=0
fail=0
assert() {
  if [ "$2" = "0" ]; then printf '  PASS  %s\n' "$1"; pass=$((pass + 1))
  else printf '  FAIL  %s - %s\n' "$1" "$3"; fail=$((fail + 1)); fi
}

said() {
  printf '{"hook_event_name":"SessionStart","session_id":"%s"}' "$1" \
    | bash "$hook" \
    | python3 -c 'import json,sys; print(json.load(sys.stdin)["hookSpecificOutput"]["additionalContext"])'
}

printf 'Test group: a session is told how to watch a pull request\n'

rules="$(said first)"

for words in '/pr-watcher-watch-pull-request' '[agent] ' 'merging the base in' 'Never rebase a pushed branch and never force-push it'; do
  printf '%s' "$rules" | grep --quiet --fixed-strings "$words"
  assert "the rules say: $words" "$?" "a session is not told it"
done

folder="$(printf '%s' "$rules" | sed -n 's|.*Its script is `\(.*\)/pr-watch`.*|\1|p')"
[ -f "$folder/pr-watch" ]
assert "the script's folder named is where pr-watch is" "$?" "the folder named holds no pr-watch: '$folder'"

printf '%s' "$rules" | grep --quiet --fixed-strings '{scripts}'
assert "the placeholder is filled in" "$(( $? == 0 ? 1 : 0 ))" "a session is shown {scripts}"

printf '%s' "$rules" | grep --quiet --fixed-strings 'pr-comments'
assert "the rules do not need another plugin" "$(( $? == 0 ? 1 : 0 ))" "the rules name pr-comments"

[ "$(printf '%s' "$rules" | wc -l)" -le 12 ]
assert "the rules stay short" "$?" "more than a dozen lines are printed at every start"

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
