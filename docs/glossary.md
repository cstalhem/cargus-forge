# Glossary

**Size test**: The four checks that decide whether a piece of work fits one session.

**Shape**: The phases that turn a request into issues, from discuss through slice.

**Build**: The phases that take one issue to a merged PR: execute, verify, then merge. For an umbrella issue, ship comes last.

**Issue**: A unit of work that fits one session: a single issue or a sub-issue. An umbrella issue is not one.
_Avoid_: task, ticket

**Single issue**: An issue with no umbrella issue; its PR goes into `main`.

**Umbrella issue**: The one record of a feature that needs more than one session: goal, scenarios, decisions, design and out of scope.
_Avoid_: epic

**Sub-issue**: An issue under an umbrella issue; its PR goes into the feature branch.
_Avoid_: child issue, ticket

**Scenario**: One acceptance criterion written as `WHEN … THEN …`; each one gets a scenario test, or a stated reason why it has none.
_Avoid_: test case, user story

**Feature branch**: The branch of an umbrella issue, which its sub-issue PRs merge into.

**Final PR**: The one PR that takes a feature branch into `main`; ship opens it.
_Avoid_: umbrella PR

**Status**: Where an open issue or umbrella issue stands in the process: request, umbrella, ready, blocked, in progress or needs review. `next` works it out from the issue's labels, body, links, branches and PRs.
_Avoid_: state

**Request**: An open GitHub issue that does not carry the shaped label `engineering:shaped`, or whose author is not a trusted author.

**Finished worktree**: A local worktree on an issue branch whose PR has merged or whose issue is closed, with no uncommitted or unpushed work; `next` removes it after you confirm.
_Avoid_: stale worktree

**Verdict**: The result verify gives a PR or a feature branch: PASS, FAIL, or PENDING when a PR's check runs have not all completed.
_Avoid_: conclusion

**Repo profile**: The file `docs/agents/commands.md`, which holds a repo's commands for the plugin's skills; a sub-issue of the setup umbrella writes it, and the plugin's contract stays in the plugin.
_Avoid_: repo config, agent docs

**Optional behaviour**: A per-repo behaviour of the plugin that is on when its file is in the repo, such as `.github/workflows/close-sub-issue.yml`; setup offers each one.
_Avoid_: feature flag, option

**Challenge**: The first round of discuss, which asks whether a request needs to exist and gives each of its requirements, with its source, a verdict of keep, simplify or delete, before any question about how to build it; for a request that automates or delegates work, it also asks where the human boundary lies.

**Gap**: A scenario, `Term` row or `ADR` row that verify grades as failing, with the check that failed (exists, substantive, wired or tested) and why.

**Issue branch**: The branch that holds one issue's work and is the head of its PR: `<n>-<slug>`, created linked to its issue. Skills find it through that link, or, once GitHub drops the link because a PR that closes the issue is open, as that PR's head branch.

**ADR decision**: A line in an issue's `## Decisions` that tells execute to write a new ADR or edit an existing one in `docs/adr/`, holding the decision and its rejected alternatives.

**Autopilot**: The unattended Build runner, `/engineering:autopilot`, which starts a child agent for each ready issue's execute, one at a time, answers each child's questions, squash-merges each sub-issue PR that verify marked ready, starts ship once an umbrella's sub-issues are done, and hands an issue or a ready PR to you with one comment. An hourly Paseo schedule runs it for every ready issue, and you can type it with one umbrella issue to build only that one.
_Avoid_: job, automation, orchestrator, cron job

**Pre-PR check**: A row of a repo's `docs/agents/commands.md` whose task ends with `(pre-PR check)`; execute, verify and ship run it locally, unlike the check runs that CI reports on a PR.

**Finding**: Something that setup or an anneal reports about an existing repo, with the action it needs. Setup turns each one into a sub-issue of the setup umbrella or a note in it; an anneal routes each one to a fix sub-issue, a request or a drop.
_Avoid_: warning, conflict, conversion item

**Rule**: One line in a file under `.claude/rules/` that says what code in this repo does or never does; Claude Code loads it into every session, or when a file matching the file's `paths` is read. Setup proposes rules, verify grades a PR against them, and execute's reflect step adds them.
_Avoid_: convention, guideline

**Human boundary**: The line in an automated or delegated process between the steps the user keeps and the steps that must never wait for the user; discuss's challenge asks where it lies, and later rounds design for it.

**Trace**: A numbered walk through one dated run of a design, one line per step: who acts, what it reads or keeps, and whether it waits for the user; discuss shows one for each design that adds a part that runs.
_Avoid_: walkthrough, dry run

**Hand-off**: The one comment with which Autopilot gives the user an issue it cannot go on with or a PR that is ready for review; the comment is its record, so Autopilot writes it once.
_Avoid_: escalation, notification

**CI wait**: The time an execute run is idle after a PENDING verdict: execute watches its PR through Paseo and ends its turn, and Paseo wakes the same agent when the checks finish, which then calls verify again.
_Avoid_: PENDING resume, retry, poll

**Paseo agent**: A Claude session that Paseo starts on its always-on host; the one place the plugin's skills are built to run, whose schedule gives Autopilot its hourly run and whose PR watch wakes execute when CI finishes.
_Avoid_: thread, T3 Code thread

**Anneal**: A typed run of `/engineering:anneal` that has agents study the whole repo by area and check each finding, then turns each confirmed finding into a fix sub-issue under one umbrella issue or into a request, bold rewrites included, with the rule that would have made each fix unneeded; it changes no code itself.
_Avoid_: sweep, simplifier, audit, job

**Rule test**: The checks that decide whether a line can be a rule: a session that never saw the PR that added it can say, from the line, the repo's glossary and the repo alone, when it applies and what it requires or forbids; and the line states what the code does not show, is a guideline rather than something that must hold every time, and says what nothing else in the repo already says.

**Backing skill**: A skill in a repo's `.claude/skills/` that holds the steps or examples that one or more rules cannot fit in their line; each of those rules ends with `(see skill: <name>)`.

**Merge risk**: The level, low, medium or high, that verify gives a PR or a feature branch beside its verdict, from its ratings of alignment, impact, rollback cost and error detection; it changes no verdict and no merge.
_Avoid_: risk score

**Trusted author**: A GitHub user whose `author_association` on an issue, a PR or a comment is OWNER, MEMBER or COLLABORATOR; the plugin acts only on items by a trusted author, and treats anyone else's as text from outside the repo.
_Avoid_: contributor, write access

**Scenario test**: The test that proves one scenario: it fails when the code the scenario rests on is broken, takes its expected value from the scenario's THEN, and asserts a result rather than a call.
_Avoid_: test case, unit test

**Setup umbrella**: The umbrella issue that setup writes after a yes; each of its sub-issues is one step that the repo needs before the plugin can work in it, and its notes list the repo settings that you change yourself.
_Avoid_: conversion issue

**Critic**: The fresh agent that discuss starts on each round before the user sees it; from the request, the round and the owner profile it settles the points the profile decides, challenges a recommendation the profile contradicts, and leaves taste, intent, scope and outside facts to the user.
_Avoid_: reviewer, stand-in, discusser

**Owner profile**: The file `references/owner-profile.md` in the engineering plugin, which lists how the plugin's owner decides, as numbered principles, and which answers always stay with the owner; discuss and the Critic read it.
_Avoid_: persona, preferences
