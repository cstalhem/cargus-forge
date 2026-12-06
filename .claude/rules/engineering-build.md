---
paths:
  - "plugins/engineering/**"
---

# Engineering build

- When surfaces differ in one tool call, a skill states the shared condition and payload once and branches only on the call.
- A definition shared by several decision kinds is written once for all kinds, never once per kind.
- A skill states each GitHub write and its condition in one step, and other steps point to that step.
- A skill step that branches on session state has one case per distinct action, never one case per way of reaching the same action.
- Skills match a PR's first line only against the formats execute writes (`Sub-issue #<n> of`, `Closes #<n>`).
- A skill's call to a Paseo tool passes only the fields of the schema that the host loads through ToolSearch, whatever an issue's design names, and checks the call's result, because the host can run another Paseo build.
- A test under plugins/engineering runs a script, or compares a frontmatter value, an injected command or a manifest field; it never matches a fixed phrase in a skill body, reference, README, ADR, glossary or rule file.
- A step that two or more of execute, verify and ship take is written once in references/rules.md, and each of those skills points to it.
