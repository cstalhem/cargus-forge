---
name: setup
description: Look at a repo and turn what it needs before the plugin works in it into a setup umbrella issue, with one sub-issue for each accepted proposal, after Opus agents propose the repo profile, ADRs, glossary terms and rules from the repo's own files. It changes no file in the repo: each sub-issue's PR does, through execute.
model: fable
disable-model-invocation: true
allowed-tools:
  - Bash(cat "${CLAUDE_PLUGIN_ROOT}/references/rules.md")
  - Bash(sha256sum "${CLAUDE_PLUGIN_ROOT}/templates/close-sub-issue.yml")
  - Bash(bash "${CLAUDE_PLUGIN_ROOT}/skills/setup/setup.sh")
---

# setup

## Rules
!`cat "${CLAUDE_PLUGIN_ROOT}/references/rules.md"`
- The `## Facts` and `## Findings` sections at the end of this skill are the output of `setup.sh`, which read GitHub and the repo's files when this skill loaded. Do not fetch the facts again, and do not change them.
- Setup changes no file in the repo and no repo setting. It writes the setup umbrella, its feature branch, its sub-issues and their labels, only after the user accepts.
- Every agent is a general-purpose agent started with the Agent tool, never a fork, with `model` `opus`. It changes no tracked file and writes nothing to GitHub. No second agent checks its proposals, because verify grades each entry in its PR.
- A sub-issue stands alone: set no "blocked by" link.
- The branch pattern `<n>-<slug>` and squash merge are fixed in the plugin's `references/issue-tracker.md`. Ask about neither.

## Areas
"Code" means `### Stack` is not `- none`. Step 3 runs each area's agent, and step 4 makes each area's proposal.

| Area | Agent runs when | Facts passed | Proposal when | Sub-issue title |
|---|---|---|---|---|
| Repo profile (`profile.md`) | code | `### Stack`; the `docs/agents/commands.md` line of `### Files` | the file is missing, or the agent returned a row | "Write the repo profile" when the file is missing, else "Add rows to the repo profile" |
| Close-sub-issue workflow | never | none | its line under `### Optional behaviours` says `missing` or `differs` | "Add the close-sub-issue workflow" |
| ADRs (`adrs.md`) | code, and no `- adr ·` line under `### Docs` | `### Stack` | a `- adr ·` folder other than `docs/adr/`, or the agent returned a decision | "Add the repo's ADRs to docs/adr/" |
| Glossary (`glossary.md`) | code, and no `- glossary ·` line under `### Docs` | `### Stack` | a `- glossary ·` file other than `docs/glossary.md`, or the agent returned a term | "Add the repo's glossary to docs/glossary.md" |
| Rules (`rules.md`) | code | `### Stack`; the `docs/agents/commands.md` and `.claude/rules/` lines of `### Files`; the `- rules ·` lines of `### Docs` | the agent returned a rule | "Add the repo's rules to .claude/rules/" |
| Doc conflicts | as Rules | as Rules | the rules agent returned a conflict | "Make the repo's docs agree with the plugin's contract" |

## Sub-issue bodies
Read `${CLAUDE_PLUGIN_ROOT}/references/formats.md` and write each body in its issue format. Each item of a sub-issue gets one line in `## What it delivers`, one scenario and one check. `## Verify` joins the checks with ` && `, and `## Files` lists each file and folder that the checks name. `## What it delivers` opens with one sentence on what the title says.

| Sub-issue | Item and its line | Scenario | Check |
|---|---|---|---|
| Repo profile, with rows | each row, all in one code block: form 1 below in full when the file is missing, else only the table lines to add | `WHEN docs/agents/commands.md is read THEN it holds a row for the command <command>` | `grep -qF -- '<command>' docs/agents/commands.md`, with `test -s docs/agents/commands.md` first when the file is missing |
| Repo profile, no commands (missing file, no row) | the file, in a code block: form 2 below | `WHEN docs/agents/commands.md is read THEN it starts with the heading "# Commands" and holds the sentence "This repo has no build, tests or lint."` | `grep -q '^This repo has no build, tests or lint\.' docs/agents/commands.md` |
| Close-sub-issue workflow | the file, a byte-identical copy of the plugin's `templates/close-sub-issue.yml` | `WHEN .github/workflows/close-sub-issue.yml is read THEN its SHA-256 checksum is <checksum>` | `test "$(sha256sum .github/workflows/close-sub-issue.yml \| cut -d ' ' -f 1)" = <checksum>` |
| ADRs | each moved folder, whose ADRs leave it | `WHEN docs/adr/ is read THEN it holds each ADR of <folder>/ in the plugin's format` | `test -f docs/adr/README.md && test ! -e <folder>` |
| | each decision: `- <title>: <source>` | `WHEN docs/adr/README.md is read THEN it indexes an ADR titled <title>` | `grep -qF -- '<title>' docs/adr/README.md` |
| Glossary | each moved file, whose terms leave it and join `docs/glossary.md` once each | `WHEN docs/glossary.md is read THEN it holds each term of <file> in the plugin's format` | `test -s docs/glossary.md && test ! -e <file>` |
| | each term: `- <Term>: used in <file:line>` | `WHEN docs/glossary.md is read THEN it holds an entry for <Term>` | `grep -qF -- '**<Term>**' docs/glossary.md` |
| Rules | each rule: `- <rule>: <shown>` | `WHEN .claude/rules/<area>.md is read THEN it holds <rule>` | `grep -qF -- '<rule>' .claude/rules/<area>.md` |
| | each line that a rule moves out of its doc | `WHEN <doc> is read THEN it does not hold "<line>"` | `! grep -qF -- '<line>' <doc>` |
| Doc conflicts | each conflict: `- <file:line>: "<line>" becomes "<becomes>" (<why>)` | `WHEN <file> is read THEN it holds "<becomes>" and not "<line>"` | `grep -qF -- '<becomes>' <file> && ! grep -qF -- '<line>' <file>` |

`<checksum>` is the one under `## Template checksum`. The ADR body's `## Decisions` holds one `ADR` decision with `new: <title>` for each decision, and the glossary body's holds one `Term` decision for each term, filled in from what the agent returned.

## Commands forms
Form 1 has one row for each accepted command:
```markdown
# Commands

| Task | Command |
|---|---|
| <task> | `<command>` |
```
Form 2:
```markdown
# Commands

This repo has no build, tests or lint.
```

## Steps
1. **Check.** If the end of this skill holds a `setup.sh error:` line instead of the Facts, show it and stop.
2. **Open umbrella.** If `### Setup umbrella` lists an issue, name each one as `#<n> · <title>`, say that setup writes nothing while one is open, and end.
3. **Analyse.** Start one agent for each area whose agent runs, all in one message, so that they run in parallel. Its prompt says: read `${CLAUDE_PLUGIN_ROOT}/skills/setup/briefs/<agent file>` and follow it, with `${CLAUDE_PLUGIN_ROOT}` as the plugin folder, then holds the area's facts. Each agent's answer comes back in your context, in no file.
4. **Plan.** Each area whose proposal condition holds becomes one sub-issue and one numbered question, written so that "yes" is the recommended answer.
   - A profile row is a pre-PR check, with ` (pre-PR check)` after its task, only when its kind is `check` and its run is `pass`.
   - The notes for the user are each line under `## Findings` other than `- none`, and one for each profile row whose run is `fail`: `- <command> fails on the current tree (<failure line>), so its row is not a pre-PR check. Fix it, then add "(pre-PR check)" to its task.`
   - If there is no proposal and no note, the screen is the line `Everything is up to date. Setup writes nothing.`, and you end. If there are notes and no proposal, the umbrella's `## Scenarios` is `- none`, and the one question is to write the umbrella with its notes.
   - **Umbrella body:** its first line is `<!-- engineering:setup umbrella -->`. Then, in the umbrella format: `## Goal` is `<repo> is ready for the plugin once each sub-issue is merged.`; `## Scenarios` holds the scenarios of each accepted sub-issue; `## Decisions` is `- none`; `## Design` says in one sentence that each sub-issue is one step that the repo needs before the plugin works in it, that each one stands alone, and that the final PR into `main` is the review, then the line `For you to do:` and one line for each note, or `- none`; `## Out of scope` is `- Changing a repo setting`.
5. **Show.** Your reply is these parts, in this order, and nothing else:
   1. `# Setup for <repo>`.
   2. `## What setup will write`: one line each for the umbrella and its feature branch, then `### <sub-issue title>` and its draft body for each proposal. Say that each sub-issue's PR, not setup, changes the repo's files.
   3. `## For you to do`: each note, or `- none`.
   4. `## Questions`: the numbered questions, each naming the sub-issue it writes and what its PR will add, then the line `Answer "yes", "yes, except <numbers>" or "no".`
6. **Answer.** The user's next message answers. "yes" accepts every question, "yes, except <numbers>" every question but those, and "no" none. If the answer is unclear, ask again. If it accepts none, reply `Setup wrote nothing.`, and end.
7. **Write.** In this order, writing each body to a file and reading each write back as the rules say:
   1. Create the umbrella issue titled `Set up <repo> for the plugin`. Stop if its body is not the file you wrote. Then add `engineering:shaped`, and after that `engineering:umbrella`.
   2. Create the feature branch `<u>-setup`, with `<u>` the umbrella's number, from `main`.
   3. For each accepted sub-issue, create it with its title and body, set its parent to the umbrella, and stop if the parent is not `<u>`. Then add `engineering:shaped` to it.
8. **Report.** Your reply is the URL of the umbrella issue, of its feature branch and of each sub-issue, then the next step: Autopilot builds the umbrella issue, or `/engineering:execute #<first sub-issue>` by hand. It ends with the line `Setup changed no file in the repo.`

## Template checksum
!`sha256sum "${CLAUDE_PLUGIN_ROOT}/templates/close-sub-issue.yml"`

!`bash "${CLAUDE_PLUGIN_ROOT}/skills/setup/setup.sh"`
