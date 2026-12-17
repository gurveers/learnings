#!/bin/bash
# Tests for check-criteria.sh. Run: bash .github/scripts/check-criteria.test.sh
# A fake gh serves the ticket and PR text, so nothing touches GitHub.
set -u
SCRIPT="$(cd "$(dirname "$0")" && pwd)/check-criteria.sh"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
pass=0; fail=0
mkdir -p "$T/bin"
cat > "$T/bin/gh" <<'G'
#!/bin/bash
f="$FAKE/$(printf '%s' "$2" | sed 's|.*{repo}/||; s|/|-|g')"
[ -f "$f" ] && cat "$f" || exit 1
G
chmod +x "$T/bin/gh"; export PATH="$T/bin:$PATH"

TICKET='## What it does
- [ ] not a criterion, wrong section

## Acceptance criteria
- [ ] AC1: saving shows the note in the list (R1)
- [ ] AC2: an empty note cannot be saved

## Notes
- [ ] also not a criterion'
BOTH='class NoteTest {
  // proves #12 AC1
  @Test
  fun saved() {}

  // proves #12 AC2
  @Test fun empty() {}
}'
# name, exit, expected text, absent text, args, setup run in the repo
check() {
  local name=$1 want=$2 text=$3 absent=$4 args=$5 setup=$6 d="$T/c$((pass+fail))"
  export FAKE="$d.fake"; mkdir -p "$FAKE" "$d/app/src/main" "$d/app/src/test/kotlin"; cd "$d" || exit 2
  git init -q -b main .; echo 'class A' > app/src/main/A.kt; git add -A
  git -c user.name=t -c user.email=t@example.com commit -qm base; git switch -qc work
  printf '%s\n' "$TICKET" > "$FAKE/issues-12"; printf 'Closes #12\n' > "$FAKE/pulls-5"
  TEST=app/src/test/kotlin/NoteTest.kt; printf '%s\n' "$BOTH" > "$TEST"
  eval "$setup"; git add -A; git -c user.name=t -c user.email=t@example.com commit -qm change --allow-empty
  out=$(bash "$SCRIPT" $args 2>&1); rc=$?
  if [ $rc = "$want" ] && printf '%s' "$out" | grep -qF -- "$text" && { [ -z "$absent" ] || ! printf '%s' "$out" | grep -qF -- "$absent"; }; then pass=$((pass+1))
  else fail=$((fail+1)); echo "FAIL: $name (want $want with '$text', got $rc)"; printf '%s\n' "$out" | sed 's/^/    /'; fi
}
I="--issue 12"; P="--pr 5 --base main"
check "all covered"                  0 "every one has a test"  "NO TEST"   "$I" true
check "other sections are ignored"   0 "tested   #12 AC1"      "not a crit" "$I" true
check "one missing"                  1 "NO TEST  #12 AC2"      "NO TEST  #12 AC1" "$I" 'sed -i.bak "/AC2/d" $TEST; rm $TEST.bak'
check "wrong ticket number"          1 "NO TEST  #12 AC1"      ""  "$I" 'sed -i.bak "s/#12 AC1/#13 AC1/" $TEST; rm $TEST.bak'
check "AC1 doesn't match AC10"       1 "NO TEST  #12 AC1:"     ""  "$I" 'sed -i.bak "s/#12 AC1/#12 AC10/" $TEST; rm $TEST.bak'
check "ignored test doesn't count"   1 "NO TEST  #12 AC2"      ""  "$I" 'sed -i.bak "s/@Test fun empty/@Ignore @Test fun empty/" $TEST; rm $TEST.bak'
check "tag with no test under it"    1 "NO TEST  #12 AC2"      ""  "$I" 'sed -i.bak "s/@Test fun empty/fun empty/" $TEST; rm $TEST.bak'
check "tag above other code"         1 "NO TEST  #12 AC2"      ""  "$I" 'sed -i.bak "s/@Test fun empty() {}/val x = 1\n  @Test fun empty() {}/" $TEST; rm $TEST.bak'
check "tag at the end of the file"   1 "NO TEST  #12 AC2"      ""  "$I" 'printf "// proves #12 AC1\n@Test fun a() {}\n// proves #12 AC2\n" > $TEST'
check "tag in app code"              1 "NO TEST  #12 AC1"      ""  "$I" 'git mv -f $TEST app/src/main/NoteTest.kt 2>/dev/null || mv $TEST app/src/main/NoteTest.kt'
check "two tags on one test"         0 "every one has a test"  ""  "$I" 'printf "// proves #12 AC1\n// proves #12 AC2\n@Test\nfun both() {}\n" > $TEST'
check "screenshot test counts"       0 "every one has a test"  ""  "$I" 'mkdir -p app/src/screenshotTest; printf "// proves #12 AC2\n@PreviewTest\n@Preview\n@Composable\nfun P() {}\n" > app/src/screenshotTest/P.kt; sed -i.bak "/AC2/d" $TEST; rm $TEST.bak'
check "a plain preview doesn't"      1 "NO TEST  #12 AC2"      ""  "$I" 'printf "// proves #12 AC1\n@Test fun a() {}\n// proves #12 AC2\n@Preview\nfun P() {}\n" > $TEST'
check "by hand is listed, not failed" 0 "by hand  #12 AC3"     ""  "$I" 'sed -i.bak "s/^## Notes/- [ ] AC3: feels smooth (by hand)\n&/" $FAKE/issues-12'
check "unnumbered criterion"         1 "with no number"        ""  "$I" 'sed -i.bak "s/AC2: //" $FAKE/issues-12'
check "no numbers at all"            1 "no numbered criteria"  ""  "$I" 'sed -i.bak "s/AC[12]: //" $FAKE/issues-12'
check "same number twice"            1 "uses a number twice"   ""  "$I" 'sed -i.bak "s/AC2:/AC1:/" $FAKE/issues-12'
check "ticked boxes still checked"   1 "NO TEST  #12 AC2"      ""  "$I" 'sed -i.bak "s/\[ \]/[x]/" $FAKE/issues-12; sed -i.bak "/AC2/d" $TEST; rm $TEST.bak'
check "unreadable ticket isn't a pass" 2 "NOT CHECKED"         "every one" "$I" 'rm $FAKE/issues-12'
check "PR finds its ticket"          0 "tested   #12 AC1"      ""  "$P" true
check "PR closing two tickets"       1 "couldn"                "every one" "$P" 'printf "Closes #12, fixes #13\n" > $FAKE/pulls-5; printf "## Acceptance criteria\n- [ ] AC1: couldnt\n" > $FAKE/issues-13'
check "hint in a comment isn't a link" 1 "closes no ticket"    ""  "$P" 'printf "<!-- Closes #12 -->\n" > $FAKE/pulls-5; echo x >> app/src/main/A.kt'
check "app change with no ticket"    1 "closes no ticket"      ""  "$P" 'echo "docs" > $FAKE/pulls-5; echo x >> app/src/main/A.kt'
check "docs change with no ticket"   0 "Nothing to check"      ""  "$P" 'echo "docs" > $FAKE/pulls-5; echo x > README.md'
check "unreadable PR isn't a pass"   2 "NOT CHECKED"           ""  "$P" 'rm $FAKE/pulls-5'
check "no number given"              2 "needs an issue"        ""  ""  true
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
