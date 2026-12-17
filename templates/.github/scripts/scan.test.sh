#!/bin/bash
# Tests for scan.sh. Run: bash .github/scripts/scan.test.sh
# Fake scanners stand in for the real ones, so this tests the script's
# decisions, not the scanners. If betterleaks is installed, two more cases
# run against it for real.
set -u
SCRIPT="$(cd "$(dirname "$0")" && pwd)/scan.sh"
REAL=$(command -v betterleaks || true)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
pass=0; fail=0
mkdir -p "$T/both" "$T/none" "$T/base"
for c in bash grep mktemp rm cat git; do ln -s "$(command -v $c)" "$T/base/$c"; done
cat > "$T/both/betterleaks" <<'S'
#!/bin/bash
echo "bl-args: $*"; exit "${BL:-0}"
S
cat > "$T/both/osv-scanner" <<'S'
#!/bin/bash
echo "osv-args: $*"
while [ $# -gt 0 ]; do [ "$1" = --lockfile ] && cat "$2"; shift; done
exit "${OSV:-0}"
S
chmod +x "$T/both/"*

# name, expected exit, expected text, text that must be absent, setup, args, [bin dir]
check() {
  local name=$1 want=$2 text=$3 absent=$4 setup=$5 args=$6 bin=${7:-both} d="$T/c$((pass+fail))"
  mkdir -p "$d/app"; cd "$d" || exit 2
  printf '%s\n' '# comment' 'com.ships:lib:1.0=debugRuntimeClasspath,releaseRuntimeClasspath' \
    'com.tool:lint:2.0=lintClasspath' 'com.only:release:3.0=releaseRuntimeClasspath' \
    'com.test:near:4.0=releaseRuntimeClasspathCopy' 'empty=' > app/gradle.lockfile
  out=$(eval "$setup"; PATH="$T/$bin:$T/base" bash "$SCRIPT" $args 2>&1); rc=$?
  if [ $rc = "$want" ] && printf '%s' "$out" | grep -qF -- "$text" && { [ -z "$absent" ] || ! printf '%s' "$out" | grep -qF -- "$absent"; }; then pass=$((pass+1))
  else fail=$((fail+1)); echo "FAIL: $name (want $want with '$text', got $rc)"; printf '%s\n' "$out" | sed 's/^/    /'; fi
}
check "all clean"                    0 "libraries clean"     "NOT RUN"  "true" ""
check "secret found"                 1 "secrets FOUND"       ""         "export BL=1" ""
check "vulnerable library"           1 "libraries FOUND"     ""         "export OSV=1" ""
check "both scans run after a find"  1 "libraries clean"     ""         "export BL=1" "all"
check "secrets only"                 0 "secrets clean"       "libraries" "export OSV=1" "secrets"
check "libraries only"               0 "libraries clean"     "secrets"  "export BL=1" "libraries"
check "scanner crash isn't clean"    2 "secrets NOT RUN"     "secrets clean" "export BL=80" ""
check "osv error isn't clean"        2 "libraries NOT RUN"   "libraries clean" "export OSV=127" ""
check "missing tools aren't clean"   2 "not installed"       "clean"    "true" "" none
check "a find beats a failed scan"   1 "libraries NOT RUN"   ""         "export BL=1 OSV=127" ""
check "no lockfile isn't clean"      2 "no app/gradle.lockfile" "libraries clean" "rm app/gradle.lockfile" ""
check "nothing shipped in lockfile"  2 "lists nothing"       "libraries clean" "echo 'a:b:1=lintClasspath' > app/gradle.lockfile" ""
check "shipped library is scanned"   0 "com.only:release:3.0" "com.tool:lint" "true" "libraries"
check "similar name is not shipped"  0 "com.ships:lib:1.0"   "com.test:near" "true" "libraries"
check "inline allow is switched off" 0 "--no-allow-signatures" ""       "true" "secrets"
check "secrets are redacted"         0 "--redact"            ""         "true" "secrets"
check "ignore file is used"          0 "--ignore-file"       ""         "mkdir .github; touch .github/betterleaks-ignore" "secrets"
check "bad argument"                 2 "usage:"              ""         "true" "everything"

if [ -n "$REAL" ]; then
  ln -sf "$REAL" "$T/none/betterleaks"
  key="ghp_$(printf 'dKLzdocJ2isAjIhK%s' 'tJ0RlgLKOmxgJTeKdNnF')"   # split, so this file isn't a finding
  repo() { rm -rf "$T/r"; git init -q -b main "$T/r"; cd "$T/r" || exit 2; printf '%s\n' "$1" > K.kt; git add -A; git -c user.name=t -c user.email=t@example.com commit -qm x; }
  real() { out=$(PATH="$(dirname "$REAL"):$PATH" bash "$SCRIPT" secrets 2>&1); rc=$?; if [ $rc = "$2" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1 (want $2, got $rc)"; printf '%s\n' "$out"; fi; }
  repo 'val title = "Save"';                             real "real scanner: clean repo" 0
  repo "val t = \"$key\" // betterleaks:allow";          real "real scanner: key behind an allow comment" 1
else echo "(betterleaks not installed: 2 real cases skipped)"; fi
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
