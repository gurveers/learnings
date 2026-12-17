#!/bin/bash
# Does every acceptance criterion in the ticket have a test?
#
# A ticket numbers its criteria:      - [ ] AC2: an empty note can't be saved
# A test says which one it proves, on a comment line right above it:
#                                     // proves #12 AC2
#                                     @Test fun emptyNoteCannotBeSaved() { ... }
# A criterion only a person can judge ends in (by hand). Those are listed,
# so you can see how many there are, but not failed.
#
# This proves a test exists and isn't switched off. It can't tell whether the
# test is any good: the reviewer and you do that.
#
# Usage: check-criteria.sh --issue <N>                 (locally, in /verify)
#        check-criteria.sh --pr <N> --base <ref>       (in CI)
# Exit: 0 covered, 1 something isn't, 2 couldn't check.
set -u
issue=""; pr=""; base=""
while [ $# -gt 0 ]; do
  case "$1" in
    --issue) issue=${2:-}; shift 2 || exit 2 ;;
    --pr)    pr=${2:-}; shift 2 || exit 2 ;;
    --base)  base=${2:-}; shift 2 || exit 2 ;;
    *) echo "usage: check-criteria.sh --issue <N> | --pr <N> --base <ref>" >&2; exit 2 ;;
  esac
done
case "$issue$pr" in ''|*[!0-9]*) echo "criteria: needs an issue or PR number" >&2; exit 2 ;; esac

issues=$issue
if [ -n "$pr" ]; then
  body=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq '.body // ""') || { echo "criteria: NOT CHECKED, couldn't read PR #$pr" >&2; exit 2; }
  # Template hints sit in HTML comments, so drop those before looking.
  issues=$(printf '%s' "$body" | tr '\r\n' '  ' | sed 's/<!--[^>]*-->//g' |
    grep -oiE '\b(close[sd]?|fix(e[sd])?|resolve[sd]?):? +#[0-9]+' | grep -oE '[0-9]+' | sort -un)
  if [ -z "$issues" ]; then
    changed=$(git diff --name-only "$base"...HEAD) || { echo "criteria: NOT CHECKED, unknown base '$base'" >&2; exit 2; }
    if printf '%s\n' "$changed" | grep -qE '(^|/)src/main/'; then
      echo "criteria: this PR changes the app but closes no ticket. Add \"Closes #N\"." >&2; exit 1
    fi
    echo "criteria: no ticket, and no app code changed. Nothing to check."; exit 0
  fi
fi

# "<issue> <AC>" for each tag that sits right above a live test.
# (A function, because macOS's bash 3.2 can't parse `case` inside $( ).)
tags() {
  git ls-files -z --cached --others --exclude-standard -- '*.kt' |
  while IFS= read -r -d '' f; do
    printf '%s' "/$f" | grep -qE '/src/(test|androidTest|screenshotTest)[A-Za-z]*/' && [ -f "$f" ] || continue
    awk '
      function reset() { n = 0; test = 0; off = 0 }
      FNR == 1 { reset() }
      match($0, /^[ \t]*\/\/ *proves +#[0-9]+ +AC[0-9]+/) {
        t = $0; sub(/^[ \t]*\/\/ *proves +#/, "", t); split(t, p, /[ \t]+/)
        ac = p[2]; sub(/[^0-9AC].*$/, "", ac); tag[++n] = p[1] " " ac; next }
      n && /@(Ignore|Disabled)/ { off = 1 }
      n && /@(Test|ParameterizedTest|PreviewTest)([^A-Za-z]|$)/ { test = 1 }
      n && /(^|[ \t])fun[ \t]/ { if (test && !off) for (i = 1; i <= n; i++) print tag[i]; reset(); next }
      n && /^[ \t]*($|\/\/|@|\/?\*)/ { next }
      n { reset() }
    ' "$f"
  done | sort -u
}
proven=$(tags)

bad=0
for i in $issues; do
  text=$(gh api "repos/{owner}/{repo}/issues/$i" --jq '.body // ""' | tr -d '\r') || text=""
  [ -n "$text" ] || { echo "criteria: NOT CHECKED, couldn't read ticket #$i" >&2; exit 2; }
  boxes=$(printf '%s\n' "$text" | awk '/^#+ /{on=(tolower($0) ~ /acceptance criteria/)} on' | grep -E '^ *[-*] \[[ xX]\]')
  lines=$(printf '%s\n' "$boxes" | grep -E '\] AC[0-9]+:')
  unnumbered=$(printf '%s\n' "$boxes" | grep -vE '\] AC[0-9]+:' | grep -v '^$')
  if [ -z "$lines" ]; then echo "criteria: ticket #$i has no numbered criteria (AC1:, AC2: ...)" >&2; bad=1; continue; fi
  if [ -n "$unnumbered" ]; then bad=1; echo "criteria: ticket #$i has criteria with no number:" >&2; printf '%s\n' "$unnumbered" | sed 's/^/    /' >&2; fi
  twice=$(printf '%s\n' "$lines" | grep -oE 'AC[0-9]+:' | sort | uniq -d | tr -d ':\n')
  if [ -n "$twice" ]; then bad=1; echo "criteria: ticket #$i uses a number twice: $twice" >&2; fi
  while IFS= read -r l; do
    ac=$(printf '%s' "$l" | grep -oE 'AC[0-9]+' | head -1)
    say=$(printf '%s' "$l" | sed -E 's/^ *[-*] \[[ xX]\] //')
    if printf '%s' "$l" | grep -qiE '\(by hand\) *$'; then echo "  by hand  #$i $say"
    elif printf '%s\n' "$proven" | grep -qxF "$i $ac"; then echo "  tested   #$i $say"
    else bad=1; echo "  NO TEST  #$i $say"; fi
  done <<EOF
$lines
EOF
done
[ "$bad" -eq 0 ] && { echo "criteria: every one has a test or is marked (by hand)"; exit 0; }
echo "criteria: not all covered. Write the test, then put // proves #<ticket> AC<n> above it." >&2
exit 1
