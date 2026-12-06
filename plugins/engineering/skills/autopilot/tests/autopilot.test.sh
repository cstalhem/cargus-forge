#!/usr/bin/env bash
set -u

here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
plugin=$(CDPATH= cd -- "$here/../../.." && pwd)
skill=$plugin/skills/autopilot/SKILL.md
readme=$plugin/README.md
manifest=$plugin/.claude-plugin/plugin.json
old_skill="autopilot-""t3"
old_server="t3-""code"
failures=0

expect() {
  local desc=$1
  shift
  if "$@"; then
    echo "ok: $desc"
  else
    echo "FAIL: $desc"
    failures=$((failures + 1))
  fi
}

frontmatter=$(awk 'NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit } NR > 1' "$skill" 2>/dev/null)
expect "the skill is typed as /engineering:autopilot" \
  grep -qx 'name: autopilot' <<<"$frontmatter"
expect "the frontmatter has disable-model-invocation: true" \
  grep -qx 'disable-model-invocation: true' <<<"$frontmatter"

description=$(jq -r .description "$manifest")
expect "the plugin README's first paragraph is plugin.json's description" \
  test "$(sed -n 3p "$readme")" = "$description"

expect "WHEN the plugin is searched for the old skill's name THEN its folder is gone" \
  test ! -e "$plugin/skills/$old_skill"
mentions=$(cd "$plugin" && grep -rIl -e "$old_skill" .)
expect "WHEN the plugin is searched for the old skill's name THEN no file mentions it: ${mentions:-none}" \
  test -z "$mentions"

holders=$(cd "$plugin" && grep -rIl -e "$old_server" skills references README.md)
expect "WHEN the skills, references and README are searched for the T3 tool server THEN only discuss holds it: ${holders:-none}" \
  test "$holders" = "skills/discuss/SKILL.md"

if [ "$failures" -ne 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
