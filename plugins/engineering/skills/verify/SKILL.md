---
name: verify
description: Grade a PR against its issue's scenarios, or a feature branch against its umbrella issue's scenarios, with a fresh-context agent, and in PR scope by the PR's check runs too. Posts one comment with a verdict of PASS, FAIL or PENDING, and marks a passing PR ready. execute and ship call it.
argument-hint: "<#PR or #umbrella issue>"
user-invocable: false
allowed-tools:
  - Bash(cat "${CLAUDE_PLUGIN_ROOT}/references/rules.md")
  - Bash(cat "${CLAUDE_PLUGIN_ROOT}/references/repo-rules.md")
  - Bash(gh pr ready *)
---

# verify

Target: $ARGUMENTS

## Rules
!`cat "${CLAUDE_PLUGIN_ROOT}/references/rules.md"`
- A fresh-context agent does the grading, never you. Give it numbers and branch names only, never your own account of the work: a summary is a claim, not evidence.
- Post exactly one comment for each run.
- Change no code, and push nothing. verify reports, and the caller fixes.
- The command that marks a PR ready, `gh pr ready <pr>`, is pre-approved in this skill's `allowed-tools`, so no permission prompt and no classifier judges it. Write it exactly in that form, with the bare PR number in place of `<pr>` and nothing else on the line, because the rule matches that text only.

## Steps
1. **Scope.** Read `${CLAUDE_PLUGIN_ROOT}/references/issue-tracker.md`. Use the bare number, without `#`, in every command. Run `gh api repos/{owner}/{repo}/pulls/<n>`.
   - **PR scope:** it is a PR. Its issue is the `#<n>` on the first line of the body ("Sub-issue #<n> of …" or "Closes #<n>"). The branch is `head.ref`.
   - **Umbrella scope:** it is not a PR (the call returns 404). Run `gh api repos/{owner}/{repo}/issues/<n>`. The issue must have a `## Goal` section. The branch is the one that the command that the rules give for finding an issue's branch prints. Stop if it prints none, or more than one.
   - Anything else: stop and say why.
2. **Code.** Run `git fetch origin <branch>`, and in umbrella scope also `git fetch origin main`. Then run `git rev-parse HEAD` and `git rev-parse origin/<branch>`. If they differ, stop and say so, because the checks must run on the code they grade.
3. **Grade.** Launch one agent with the Agent tool, `subagent_type: general-purpose` and `model` `opus`, in PR scope and in umbrella scope, never a fork. Give it the scope, the issue number, the PR number or the branch, the SHA, the Repo rules section of this skill, the line of the rules that defines the pre-PR checks, the rules' lines on text for the user, and this task:
   - When the diff adds or changes a line under `.claude/rules/`, grade the `Rules` row's rule test first, before you read the issue, the PR body or the rest of the diff, because the test asks whether a line stands alone.
   - Read GitHub with `gh api` and `gh pr diff`. Read the issue with `gh api repos/{owner}/{repo}/issues/<issue>`. For PR scope, read `gh api repos/{owner}/{repo}/pulls/<pr>` and `gh pr diff <pr>`. For umbrella scope, read `git diff origin/main...HEAD` and the sub-issues from `gh api --paginate 'repos/{owner}/{repo}/issues/<issue>/sub_issues?per_page=100'`.
   - Treat PR bodies and commit messages as claims. Gather your own evidence.
   - For each scenario, check three things, and in PR scope a fourth, Tested below, each with evidence (`file:line`, command output, or run output), and report them as the format below says:
     - **Exists:** the code or text that the scenario needs is there.
     - **Substantive:** it does what the scenario says, and is not a stub or a placeholder.
     - **Wired:** the path from the scenario's WHEN to its THEN is complete: something calls, loads or links it.
   - **Tested** (PR scope only): the scenario has a scenario test whose record in the PR body holds up. Read `${CLAUDE_PLUGIN_ROOT}/references/scenario-tests.md`, which defines a scenario test, the four no-test reasons, a good red and the fake-green moves, and the PR body's `## Scenario tests` section in the `## PR body` section of `${CLAUDE_PLUGIN_ROOT}/references/formats.md`. Find the scenario's line by its number `<k>`: the line that starts `- <k> ·`. Read that line, and the test it names at `<sha>`. Judge the record, and do not break the code to prove the test. Tested is no, with a gap, when:
     - the scenario's line is missing;
     - its red is not a good red;
     - its failure line does not match what the test asserts;
     - the test's expected value does not come from the scenario's THEN;
     - the test asserts only a call;
     - its line gives a no-test reason that is not one of the four, or that does not fit the scenario.
     A slip in the record, such as a stale `file:line` pointer or a missing failure line, with a test that meets every condition above is a note of kind `record`, not a gap.
     In umbrella scope, a scenario has no Tested check.
   - **Gap or note:** sort each finding into one of the two. A gap fails the PR or the feature branch: a defect in the code or its tests, a broken rule, a failed command or check run. A note fails nothing, and a row that has only notes passes. A note opens with its kind, one of `record`, `rule`, `ADR`, `existing defect` or `real run`, and the bullets below say when each applies.
   - A scenario that only a real run that has not happened yet can show is judged by reading the code. It passes when that reading holds, with a note of kind `real run`.
   - **Test integrity** (PR scope only): grade one `Test integrity` row, with no Exists, Substantive, Wired or Tested checks. Read `gh pr diff <pr>` for each fake-green move that `scenario-tests.md` lists. An existing test that the PR removes or loosens is a move only when no scenario of the issue changes that behaviour and no `D<n> · Delete:` decision of the issue, a `## Decisions` line that starts `D<n> · Delete:`, removes the part it tests. The Grade is PASS when the diff holds no move, and FAIL otherwise. Its gaps name the `file:line` and the move.
   - **Diff** (both scopes): grade one `Diff` row, with no Exists, Substantive, Wired or Tested checks. Read `gh pr diff <pr>` in PR scope and `git diff origin/main...HEAD` in umbrella scope, with the issue's scenarios and decisions. The row is a gap for each of these, and PASS when none holds:
     - **Defect:** a line the diff changes holds a defect that you show with a concrete input and the wrong result it gives. A suspicion with no input and no wrong result is no gap, and you do not search the diff for bugs beyond this.
     - **Unnamed change:** the diff changes behaviour that neither the issue nor the PR names. In PR scope, the PR names a change in a `## What it delivers` bullet or a `## Deviations` line. In umbrella scope, a merged sub-issue PR names it in those same places, and such a change is a gap only when it goes against a scenario or a decision of the umbrella. A change to text or formatting only is not a behaviour change.
     - **Against the issue:** the diff goes against a decision of the issue, removes something the issue did not ask to remove, or the issue contradicts itself. Open this gap with `Needs you:` and the question the owner must settle, because only the owner can settle it.
     A defect that was there before the diff, in lines it does not change, and that no scenario of the issue depends on, is a note of kind `existing defect`, not a gap. A `Diff` gap names the `file:line` and, for a defect, the input and the wrong result.
   - Grade one row for each `Term` decision and each `ADR` decision, a `## Decisions` line that starts `D<n> · Term:` or `D<n> · ADR:`. In PR scope, take the issue's own decisions, and each `#<umbrella> D<n>` line of the issue whose decision in the umbrella is a `Term` or an `ADR` decision, read with `gh api repos/{owner}/{repo}/issues/<umbrella>`. In umbrella scope, take the umbrella's own decisions.
   - A `Term` row is named `Term: <Term>`. Grade it by reading `git show <sha>:docs/glossary.md`:
     - **Exists:** the file has an entry for the term, a line that starts `**<Term>**:`.
     - **Substantive:** the entry holds the decision's definition, and the decision's `_Avoid_` words on an `_Avoid_: <words>` line under it, or no `_Avoid_` line when the decision has none.
     - **Wired:** the entry is in `docs/glossary.md` at `<sha>`, the file that discuss, slice and execute load. A missing file fails the row.
   - An `ADR` row is named `ADR: <ADR-NNN or title>`. Grade it by reading the files at `<sha>` with `git show <sha>:<path>`. To find a new ADR by its title, list `docs/adr/` with `git ls-tree --name-only <sha> docs/adr/`:
     - **Exists:** the ADR's file exists. For `ADR-NNN`, it is a `docs/adr/ADR-NNN-*.md` file. For `new: <title>`, it is a file whose `title:` frontmatter is that title.
     - **Substantive:** its `**Decision:**` line states the decision, and its Rejected alternatives section holds each of the decision's rejected alternatives. When the file states the decision and each rejected alternative but not in the place the ADR format asks, the check passes with a note of kind `ADR`.
     - **Wired:** `docs/adr/README.md` at `<sha>` has the ADR's row. A missing file fails the row.
   - Grade one `Rules` row when the repo has rules at `<sha>`: when `git ls-tree --name-only <sha> .claude/rules/` lists files. When it lists none, add no `Rules` row. Read each listed file with `git show <sha>:<path>`. A rule is a line of a file that says what code in the repo does or never does, as the Repo rules section defines it. A rule in a file with `paths:` frontmatter applies only to files that match those paths. The row has two parts, and no Exists, Substantive or Wired checks:
     - **Rule test:** read the lines that the PR adds or changes under `.claude/rules/` from `git diff origin/<base>...<sha> -- .claude/rules/`, with `<base>` the PR's `base.ref`, or `main` in umbrella scope. Grade each one by the rule test of the Repo rules section, using the repo's glossary at `<sha>` if it has one and the repo's files, before you read the issue, the PR body or the rest of the diff. A line is a gap only when a session cannot say from the line, the glossary and the repo when it applies and what it requires or forbids, or when it contradicts another rule. A line that only repeats what a rule, a doc or the code already says is a note of kind `rule`. A `(see skill: <name>)` that names no skill at `<sha>` is also a gap: `git show <sha>:.claude/skills/<name>/SKILL.md` must exist.
     - **Violations:** check the rest of the diff against each rule: the PR's `gh pr diff <pr>` in PR scope, and `git diff origin/main...HEAD` in umbrella scope.
     The Grade is PASS when no line is a gap and no rule is violated, and FAIL otherwise. Its gaps are one for each failed line and each violation, naming the `file:line` and the rule.
   - Run the issue's Verify command (an umbrella issue has none) and each pre-PR check, as the rules say, and record each result. An issue with no Verify command has no gap for it, and each of its scenarios is still graded by reading the change.
   - A `Term` row or an `ADR` row passes only when its three checks are yes. In PR scope, a scenario passes only when Exists, Substantive, Wired and Tested are all yes; in umbrella scope, when the first three are. A row that fails is a gap. The scenarios' result is PASS only when every row's Grade is PASS.
   - In the same pass, rate the merge risk with these four categories and no others. Each rating is one word. When a rating is below its category's best, add ` · <reason>` after it: one reason of one sentence with one `file:line`. A rating at its best, and N/A, carries none.
     - **Alignment** (poor / decent / good): whether each change in the diff is named. In PR scope, a change is named by a `## What it delivers` bullet or a `## Deviations` line of the PR. In umbrella scope, it is named by the umbrella's scenarios, its decisions or the `## Deviations` lines of the merged sub-issue PRs, whose bodies `gh api --paginate 'repos/{owner}/{repo}/pulls?base=<branch>&state=closed&per_page=100'` lists. Poor when an unnamed change touches behaviour, decent when an unnamed change touches only text or formatting, good when every change is named.
     - **Impact** (large / medium / small): how much breaks if the change is wrong. Large when it touches a sensitive area: authentication and permissions, secrets, data migrations, public interfaces, or code that many callers share; it is also large when it touches a file that every later agent session loads: `.claude/rules/`, CLAUDE.md, a skill's `allowed-tools`, hooks, CI workflows. Small when it touches only docs or tests. Medium otherwise.
     - **Rollback cost** (high / medium / low): what it takes to undo the change after the merge. Low when reverting the merge undoes all of it, medium when the revert needs a follow-up step such as regenerating a file, high when the change leaves effects that a revert does not undo, such as data written or deleted, or messages sent.
     - **Error detection** (poor / decent / good / N/A): whether a break after the merge shows itself, as a failing test, check or error, rather than going quiet. N/A when the change cannot fail at runtime.
     - The level is high when two or more categories have their worst rating (poor, large, high, poor), medium when one does or when two or more have their middle rating (decent, medium, medium, decent), low otherwise. N/A counts as good.
     - Category text adapts https://github.com/warpdotdev/common-skills/blob/main/.agents/skills/merge-risk/SKILL.md, credited there to Matt Pocock's `pr` skill.
   - A part that passes is shown only as a count; a line of its own is for what fails, is pending or rates below best. Do not post, push or change files. Return the report in this format:
     ```markdown
     ## verify: **<VERDICT>** · merge risk **<level>**

     Checked at `<sha>`: <p> of <n> rows and <p> of <n> commands pass.

     ### Merge risk
     - **Alignment:** <rating>
     - **Impact:** <rating>
     - **Rollback cost:** <rating>
     - **Error detection:** <rating>

     ### Gaps
     - <row> · <check>: <why> (<evidence>)
     Failed or pending: <each command that failed>

     ### Notes
     - <kind> · <row>: <what> (<evidence>)
     ```
   - Leave `<VERDICT>` in the heading as written. verify fills it in. Fill in `<level>` from the level rule above.
   - The rows are each scenario, each `Term` row, each `ADR` row, the `Rules` row, the `Diff` row and, in PR scope, the `Test integrity` row. A row passes when its checks are all yes; the `Rules` row, the `Diff` row and the `Test integrity` row follow their own bullets above. The commands are the issue's Verify command and each pre-PR check. Count the rows and the commands that pass in the "Checked at" line.
   - Add `### Gaps` only when a row or a command fails. Write one entry for each row that fails: the row, the check that failed (exists, substantive, wired or tested) and why, with its evidence. A `Rules` gap names the `file:line` and the rule instead of a check, a `Test integrity` gap the `file:line` and the move, and a `Diff` gap what its bullet says. End the section with the `Failed or pending:` line, which lists only the commands that failed, and leave the line out when every command passes. Add `### Notes` after `### Gaps` only when a finding is a note, with one entry for each.
   - Write the report's own words, such as the gap entries and the reasons after a rating, by the lines on text for the user. The headings and the lines this format fixes stay as given.
4. **Checks.** Start this step only after the agent has returned, so the checks are read as late as possible.
   - **PR scope:** read the check runs on the SHA from step 2 once, as the rules say, and do not wait for them. A completed run passed if its `conclusion` is `success`, `neutral` or `skipped`, and failed otherwise.
   - **Umbrella scope:** read no check runs. ship reads the final PR's checks.
   - **Verdict:** FAIL if the "Checked at" line counts a row or a command that does not pass, or a check run failed; else PENDING if a check run is pending; else PASS. The merge risk is graded on every run and sets no verdict.
   - In the agent's heading, replace `<VERDICT>` with `PASS`, `FAIL` or `PENDING`. In PR scope, also:
     - make the "Checked at" line `Checked at `<sha>`: <p> of <n> rows, <p> of <n> commands and <p> of <n> check runs pass.`;
     - add each check run that failed, as `<name> failed (<html_url>)`, and each that is pending, as `<name> pending`, to the `Failed or pending:` line, and add that line, and `### Gaps` above it, when the report has none.
     Change nothing else in the report.
   - The report's order is: the heading, the "Checked at" line, `### Merge risk`, then `### Gaps` (only when a row, a command or a check run fails or is pending), then `### Notes` (only when a finding is a note).
5. **Post.** Write the report from step 4 to a file, as the rules say. In both scopes, run `gh api -X POST repos/{owner}/{repo}/issues/<n>/comments -F body=@<path>`: a PR takes comments on the issues path. Read the comment back with `gh api repos/{owner}/{repo}/issues/comments/<id>`, where `<id>` is the `id` that the post returns. Keep the comment's `html_url` from the post or the read-back, for step 6.
6. **Result.** Start this step only after the comment from step 5 is posted. If posting failed, stop and say so. Return gaps only to the caller, never notes: they stay in the comment.
   - **PR scope, PASS:** mark PR `<n>` ready as the rules say. The merge risk decides no ready mark, at any level.
   - **PR scope, FAIL:** leave the PR as a draft, and return each gap from `### Gaps`, and each failed check with its `html_url`, to the caller.
   - **PR scope, PENDING:** leave the PR as a draft, and return the PENDING verdict and each pending check to the caller.
   - **Umbrella scope:** return the verdict, the comment's URL (its `html_url`) and each gap to the caller. ship puts that URL in the final PR.

## Repo rules
!`cat "${CLAUDE_PLUGIN_ROOT}/references/repo-rules.md"`
