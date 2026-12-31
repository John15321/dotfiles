#!/usr/bin/env bash
# Run the original build and the refactored build on the same inputs and
# diff their stdout, stderr and exit codes. Template: edit the build
# commands, the normaliser and the case list at the bottom for your project.
#
# Usage: compare-binaries.sh <base-rev>      (e.g. main or the pre-refactor sha)
# Writes outputs to $OUT/{old,new} and prints SAME/DIFF per case.
set -u
BASE=${1:?usage: compare-binaries.sh <base-rev>}
OUT=${OUT:-/tmp/cmp}
rm -rf "$OUT" && mkdir -p "$OUT/old" "$OUT/new" "$OUT/src"

# Build the base revision from a clean export, and the working tree as is.
git archive "$BASE" | tar -x -C "$OUT/src"
(cd "$OUT/src" && go build -o "$OUT/old-bin" ./cmd/...) || exit 1
go build -o "$OUT/new-bin" ./cmd/... || exit 1

# Strip values that change on every run (timestamps, random IDs, log prefixes).
norm() {
  sed -E 's/"(timestamp|@id)": "[^"]*"/"\1": X/; s/^[0-9]{4}\/[0-9]{2}\/[0-9]{2} [0-9:]{8} //' "$1"
}

same=0 different=0
run() { # run <case-name> <args...>
  local name=$1; shift
  for side in old new; do
    "$OUT/$side-bin" "$@" >"$OUT/$side/$name.out" 2>"$OUT/$side/$name.err"
    echo "exit=$?" >>"$OUT/$side/$name.err"
  done
  if diff <(norm "$OUT/old/$name.out") <(norm "$OUT/new/$name.out") >/dev/null &&
     diff <(norm "$OUT/old/$name.err") <(norm "$OUT/new/$name.err") >/dev/null; then
    echo "SAME  $name"; same=$((same + 1))
  else
    echo "DIFF  $name"; different=$((different + 1))
    diff <(norm "$OUT/old/$name.out") <(norm "$OUT/new/$name.out") | head -20
    diff <(norm "$OUT/old/$name.err") <(norm "$OUT/new/$name.err") | head -20
  fi
}

# Cases: every subcommand, every output format, real inputs, every error
# path and every --help. Keep the list long; it is the behaviour contract.
run help-root --help
# run gen-real generate --sbom testdata/real.json -o /dev/stdout
# run err-missing-flag generate
# run err-bad-input generate --sbom /nonexistent

echo "same=$same different=$different (outputs in $OUT)"
