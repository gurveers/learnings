#!/bin/bash
# Scans for leaked secrets and for shipped libraries with known
# vulnerabilities. The same script runs locally (/verify) and in CI.
# Usage: scan.sh [secrets|libraries|all]   (default: all; run at the repo root)
# Exit: 0 clean, 1 something found, 2 a scan couldn't run. A scan that
# couldn't run is never reported as clean.
set -u
what=${1:-all}
case "$what" in secrets|libraries|all) ;; *) echo "usage: scan.sh [secrets|libraries|all]" >&2; exit 2 ;; esac
found=0; broken=0
broke() { broken=1; echo "scan: $1 NOT RUN: $2" >&2; }

secrets() {
  command -v betterleaks >/dev/null 2>&1 || { broke secrets "betterleaks is not installed"; return; }
  # Inline "allow" comments are ignored, so nobody can silence a finding from
  # inside the code. Real false alarms go in the ignore file, which the bar
  # check flags for the owner.
  set -- git . --no-allow-signatures --redact --no-color
  [ -f .github/betterleaks-ignore ] && set -- "$@" --ignore-file .github/betterleaks-ignore
  betterleaks "$@"; local rc=$?
  case $rc in
    0) echo "scan: secrets clean" ;;
    1) found=1; echo "scan: secrets FOUND. Replace the key as well as removing it: git history keeps it." >&2 ;;
    *) broke secrets "betterleaks exited $rc" ;;
  esac
}

libraries() {
  command -v osv-scanner >/dev/null 2>&1 || { broke libraries "osv-scanner is not installed"; return; }
  local lock=app/gradle.lockfile tmp rc
  [ -f "$lock" ] || { broke libraries "no $lock (turn on Gradle dependency locking)"; return; }
  tmp=$(mktemp -d)
  # Only what ships. Build tools bring a long list the app can't fix.
  grep -E '=(.*,)?releaseRuntimeClasspath(,|$)' "$lock" > "$tmp/gradle.lockfile"
  if [ ! -s "$tmp/gradle.lockfile" ]; then rm -rf "$tmp"; broke libraries "$lock lists nothing for releaseRuntimeClasspath"; return; fi
  set -- scan source --lockfile "$tmp/gradle.lockfile"
  [ -f osv-scanner.toml ] && set -- "$@" --config osv-scanner.toml
  osv-scanner "$@"; rc=$?
  rm -rf "$tmp"
  case $rc in
    0) echo "scan: libraries clean" ;;
    1) found=1; echo "scan: vulnerable libraries FOUND" >&2 ;;
    *) broke libraries "osv-scanner exited $rc" ;;
  esac
}

[ "$what" = libraries ] || secrets
[ "$what" = secrets ] || libraries
[ "$found" -eq 1 ] && exit 1
[ "$broken" -eq 1 ] && exit 2
exit 0
