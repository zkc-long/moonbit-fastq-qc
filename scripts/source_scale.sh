#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
count_nonblank() { awk 'NF { n++ } END { print n + 0 }' "$1"; }
production=0
tests=0
native=0
third_party=0
while IFS= read -r -d '' file; do
  lines="$(count_nonblank "$file")"
  relative="${file#"$root"/}"
  if [[ "$relative" == native/gzip/* ]]; then
    third_party=$((third_party + lines))
  elif [[ "$file" == *.c || "$file" == *.h ]]; then
    native=$((native + lines))
  elif [[ "$file" == *test*.mbt || "$file" == *_wbtest.mbt || "$file" == *_blackbox_test.mbt ]]; then
    tests=$((tests + lines))
  else
    production=$((production + lines))
  fi
done < <(find "$root" -type f \( -name '*.mbt' -o -name '*.c' -o -name '*.h' \) ! -path '*/_build/*' ! -path '*/.worktrees/*' -print0)
printf 'production_moonbit=%s\ntest_moonbit=%s\nproject_native=%s\nthird_party_native=%s\nmoonbit_total=%s\nproject_owned_total=%s\n' "$production" "$tests" "$native" "$third_party" "$((production + tests))" "$((production + tests + native))"
