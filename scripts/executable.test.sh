#!/usr/bin/env bash
set -u

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root" || exit 1

failures=0
while IFS= read -r file; do
  if [[ ! -x $file ]]; then
    echo "FAIL $file is not executable, so a Verify command cannot run it by its path"
    failures=$((failures + 1))
  fi
done < <(git ls-files '*.test.sh')

if [[ $failures -ne 0 ]]; then
  exit 1
fi
echo "ok   every *.test.sh is executable"
