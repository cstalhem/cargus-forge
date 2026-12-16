# Issue formats

A scenario is one acceptance criterion as `WHEN <condition> THEN <result>`. Each scenario gets a scenario test, or a stated reason why it has none.

Use exactly the sections of the format, in its order, and add no other section. The one exception: when discuss rewrites an existing issue, it adds the original body at the end under `## Request`, without its own `## Request` line and with each of its headings one level deeper.

## Umbrella issue
The one record of a feature that needs more than one session.

```markdown
## Goal
<one sentence: who can do what>

## Scenarios
- WHEN <condition> THEN <result>

## Decisions
- D1 · <decision> (<ADR link if one exists>)

## Design
<modules, seams, data shapes; the trace of the accepted design when it adds a part that runs>

## Out of scope
- <item>
```

## Issue (single issue or sub-issue)
One session of work.

```markdown
## What it delivers
<one behaviour>

## Scenarios
- WHEN <condition> THEN <result>

## Decisions
- D1 · <decision>
- #<umbrella> D<n>

## Files
<paths>

## Verify
<one command that fails before the work and passes after it>
```

- The body starts with `## What it delivers`. A sub-issue's parent and blockers live only in GitHub's links, a parent link and "blocked by" links, which slice sets and reads back. The body does not list them.
- `## Decisions` is optional. Add it only if the issue settles something that its scenarios do not state, or points to an umbrella decision.
- When a sub-issue depends on an umbrella decision, point to it as `#<umbrella> D<n>`. Do not copy its text. A bare `D<n>` always means a decision of the issue itself.
- `## Verify` reads `none: reason 1, <why>` when the size test passes the issue with no verify command.

## Term decision
A decision that settles one domain term, in the `## Decisions` section of an umbrella issue or an issue. It holds the whole glossary entry for `docs/glossary.md`, in the format of `references/domain-model.md`:

```markdown
- D<n> · Term: **<Term>**: <definition> _Avoid_: <words>
```

Leave out ` _Avoid_: <words>` when the entry has no `_Avoid_` line. An issue whose work writes a `Term` entry lists `docs/glossary.md` under `## Files`.

## ADR decision
A decision that tells execute to write a new ADR or edit an existing one in `docs/adr/`, in the `## Decisions` section of an umbrella issue or an issue. It holds what the ADR needs from the discuss rounds, because execute sees only the issue. `references/adr.md` says when a decision earns one.

```markdown
- D<n> · ADR: <ADR-NNN | new: <title>> · <decision in one sentence> · Rejected: <alternative>: <why>; <alternative>: <why>
```

`ADR-NNN` edits that ADR. `new: <title>` makes a new ADR, which execute numbers when it writes it. An issue whose work writes an ADR lists its file and `docs/adr/README.md` under `## Files`.

## Unchecked-assumption and next-real-run decisions
Two decisions that record what discuss could not check before the PR merges. Both go in the `## Decisions` section of an umbrella issue or an issue.

```markdown
- D<n> · Rests on the unchecked assumption that <fact>
- D<n> · The next real run is the test: <what it will show>
```

- The first records a fact that a design rests on and that discuss could not check, which the user accepted as unchecked.
- The second replaces a scenario for a result that only a merged and synced plugin can show; such a result is not a scenario.

## Final PR body
The one PR that takes a feature branch into `main`. It closes the umbrella and each sub-issue that is still open. Where the repo runs the close-sub-issue workflow (`templates/close-sub-issue.yml`), each sub-issue closed when its PR merged into the feature branch. A repo without it leaves them open, because GitHub reads closing keywords only on PRs into the default branch. The `Verify` line links the umbrella's verify comment, because ship runs verify on the umbrella before the PR exists. `## Deviations` gathers every line of the merged sub-issue PRs' `## Deviations` sections, grouped by sub-issue, so the user reads all of them in the one PR they review. Leave the section out when no merged sub-issue PR has one.

```markdown
<one paragraph: what the feature does>

Verify: **PASS**, <URL of the umbrella's verify comment>

## Deviations
- #<sub-issue> (PR #<pr>):
  - <one line, as it stands in that PR's `## Deviations`>

Closes #<open sub-issue>
Closes #<umbrella>
```

## PR body
The PR that execute opens for a single issue or a sub-issue.

```markdown
<first line>

## What it delivers
- <change> (<D<n> | #<umbrella> D<n> | the scenario it makes pass>)

## Scenario tests
- <k> · <test file>:<line> · red: <failure line>
- <k> · no test: reason <r>, <why in one clause>

## Deviations
- <one line>
```

- The first line is `Closes #<n>` for a single issue. For a sub-issue it is "Sub-issue #<n> of #<parent>. This PR goes into `<base>`, so it has no `Closes` line."
- Each `## What it delivers` bullet is one change, and names the decision it serves (`D<n>` or `#<umbrella> D<n>`) or the scenario it makes pass. The section does not list the changes per file.
- `## Scenario tests` has one line for each of the issue's scenarios, in the issue's order. `<k>` is the scenario's place in the issue's `## Scenarios` list, counted from 1, and the line holds no WHEN … THEN text. The first form is for a scenario that has a scenario test, with the failure line of its red run. The second is for a scenario that has none, with `<r>` the number of one of the four no-test reasons.
- `## Deviations` is there only when a deviation rule was used, a question was answered from another session, or a merge conflict was settled. It has one line for each: the deviation, `Autopilot: <question> → <answer>, because <why>` for an answer from another session, or the conflict and how it was settled.
