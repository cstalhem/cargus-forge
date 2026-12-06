---
adr: 008
title: Autopilot builds ready issues unattended
status: active
---

# ADR-008: Autopilot builds ready issues unattended

- **Decision:** An hourly Paseo schedule starts a fresh agent that runs `/engineering:autopilot`, which builds each ready issue in a child agent in its own worktree, is woken by Paseo when a child's turn ends, and archives its own workspace when it waits on no child. It runs one child at a time, answers each child's questions, merges sub-issue PRs that verify marked ready, starts ship, and hands only PRs into `main` and stuck issues to the user with one comment. `/engineering:autopilot #<u>`, typed by the user, builds only umbrella issue #<u> in that agent.
- **Builds on:** [ADR-001](ADR-001-github-is-the-work-state-store.md), [ADR-004](ADR-004-skills-load-on-demand-scripts-fetch-facts.md), [ADR-006](ADR-006-engineering-runs-in-t3-code-threads.md)
- **Source:** [#224](https://github.com/cstalhem/cargus-forge/issues/224), [#262](https://github.com/cstalhem/cargus-forge/issues/262), [#265](https://github.com/cstalhem/cargus-forge/issues/265), [#368](https://github.com/cstalhem/cargus-forge/issues/368), [#367](https://github.com/cstalhem/cargus-forge/issues/367), [#404](https://github.com/cstalhem/cargus-forge/issues/404), [#501](https://github.com/cstalhem/cargus-forge/issues/501)

## Details
- **Shape stays with the user.** Autopilot runs neither discuss nor slice, and leaves requests alone. It starts at a ready issue, one with a `## Scenarios` section and no open blocker, and ends at a PR into `main`: a single issue's PR or a final PR, which the user reviews and merges. The exception is the fix sub-issues of an anneal, which [ADR-010](ADR-010-anneal-shapes-fixes-without-discuss.md) covers: anneal writes them as ready issues without discuss.
- **A typed skill, and the one Autopilot.** `autopilot` has `disable-model-invocation: true`, so it costs no context until typed, and the schedule's prompt is exactly `/engineering:autopilot` ([ADR-004](ADR-004-skills-load-on-demand-scripts-fetch-facts.md)). It loads each Paseo tool through `ToolSearch` where a step first needs it and passes only the fields of the loaded schema, so an agent whose tool does not load stops there.
- **A run is one agent.** It is the turn in which the skill is typed and each later turn that Paseo starts in the same agent. `create_agent` and `send_agent_prompt` leave `notifyOnFinish` on, so Paseo starts a turn in the run when the turn of a child that it started or answered ends, fails, needs a permission, or when the child is closed. That turn fetches the facts again and takes the steps again. Autopilot never polls a child.
- **The schedule** is `engineering: autopilot`, cron `0 * * * *`, created from a run after the user's yes with `create_schedule`: provider `claude/claude-fable-5-2`, worktree isolation, the repo's main folder as `cwd`, and `archiveOnFinish` false, so Paseo keeps each run's agent and can wake it. A schedule is Autopilot's when its prompt is exactly `/engineering:autopilot` and its `cwd` is the repo's main folder. `create_schedule` has no mode field, and a schedule takes the mode of the agent that creates it: a run proposes the schedule only when its own mode is Bypass, and reads the schedule's `modeId` back. A run reports a paused schedule, and changes an existing schedule never. The user pauses or deletes it in Paseo.
- **Bypass mode.** The hourly run and every child run in Paseo's Bypass mode, `bypassPermissions`, because no one answers a permission prompt unattended. A child's mode is set by name in `create_agent`. That a child in Bypass mode loads a typed skill, as a child in Auto mode does, is an unchecked assumption (#501 D13).
- **No state of its own.** Each turn reads the facts: Paseo's schedules and agents, each issue's status through `status.sh` ([ADR-001](ADR-001-github-is-the-work-state-store.md)), and hand-offs as comments on the issue or the PR. A child's claim on an issue is its entry in Paseo's list of agents: not archived, titled `execute #<n>` or `ship #<u>`, with the label `repo` that names the repo, whatever its status. Autopilot keeps no copy. The answer count is in the child's own messages.
- **One child at a time**, sub-issues in blocked-by order. Each child gets a workspace from `create_workspace`, a worktree branched off `origin/main`, and is started in it with `create_agent`. Its only message is the typed `/engineering:execute #<n>` or `/engineering:ship #<u>`, so execute keeps its required argument and `disable-model-invocation`. A child is working when Paseo reports it as running or initializing and it has no pending request.
- **A child's last reply is its report.** Autopilot sends a child no report instruction. execute and ship open their last reply with `<title>: stopped on a question` or `<title>: stopped: <reason>` when they stop, in every session, and with neither line when a turn only ends, such as on execute's CI wait ([ADR-006](ADR-006-engineering-runs-in-t3-code-threads.md)). Autopilot answers the first, hands the second off, and posts no hand-off for a turn that ended with neither line or for a child that Paseo reports as closed: that child keeps its claim.
- **The plugin on the host.** A child loads the engineering plugin from the host's installed copy, never from the checkout's skill files. A run checks `claude plugin list` before it starts a child.
- **Answers.** Autopilot answers a child with the child's recommended answer, or with the answer that changes no scenario and no decision of the issue, at most three times. Each answer goes through the child's pending request, when one is listed, with `respond_to_permission`, and through a message that starts with `Autopilot: answer <k> of 3`. execute records each answer under the PR's `## Deviations` as `Autopilot: <question> → <answer>, because <why>`, and ship gathers those lines into the final PR, so the user reads them at review.
- **Merges.** Autopilot squash-merges a sub-issue PR once verify has marked it ready ([ADR-002](ADR-002-feature-branch-per-umbrella.md)). It merges no single-issue PR and no final PR. execute, verify and ship merge nothing, so a Build skill run by hand changes nothing about who merges.
- **Hand-offs.** There are three: a child that asks a fourth question after three answers; a child that stopped for another reason, such as execute sending a single issue back to discuss; and a single issue's PR or a final PR that is ready for review. Each is one comment, `Autopilot: stopped, <why>` on the issue, naming the child's agent id, or `Autopilot: ready for your review` on the PR. The comment is the record, so a run hands the same thing off only once. Autopilot sends no notification of its own.
- **Models.** The run is on Fable, set by the schedule's provider and by the skill's `model` line for a typed turn. Every child, execute and ship, runs on the one Sonnet model that Paseo's model list does not mark as legacy, and a run starts no child when the list holds none or more than one. verify's grading agent runs on Opus, so a model other than the one that wrote the code grades it before an unattended merge. No part sets an effort level.
- **The end of a run.** A run waits on a child that it started or answered while that child holds a claim and its work is not yet ready for review. It then ends its turn and stays. A run that waits on no child archives its own workspace with `archive_workspace` and `PASEO_WORKSPACE_ID`, so idle runs do not pile up. It archives nothing when its working folder is the repo's main folder, because that workspace is the user's.
- **The hourly run is the backstop.** A missed wake or a missed answer waits at most one hour, because the next run reads the same facts and the same agents.
- **One umbrella issue, typed.** `/engineering:autopilot #<u>`, typed by the user in an agent in Bypass mode, builds only umbrella issue #<u>: only that umbrella's children, merges, final PR, ship and execute are in scope, and the run reads and changes no schedule. The skill's line `Umbrella issue: $ARGUMENTS` carries the argument; it is input, not state. A lost wake waits for the user to type the command again. An argument that is not an open umbrella issue with sub-issues stops the run.
- **No trial run.** The next real run is the test: Autopilot builds one ready issue in Paseo from the schedule's run to a merged sub-issue PR or a hand-off (#501 D15).

## Rejected alternatives
- **An Autopilot for T3 Code beside the Paseo one** (the `autopilot-t3` skill, replaced by #501 D1): every shared step is written twice.
- **A second, queued message that tells each child how to report** (tried on T3 Code): in Paseo it adds a turn, and every turn wakes Autopilot.
- **A scheduled run that Paseo archives when its turn ends:** the child's notice then reaches no one, so each step waits an hour.
- **A system prompt that sets the child's report wording:** a test child did not follow it.
- **Children in "Always ask" mode:** the skill does not load.
- **A mode passed to `create_schedule`:** the tool has no mode field, and a schedule takes its creator's mode.
- **Archive the run's workspace whatever its folder:** a run typed in the repo's main folder would archive the user's own workspace and every agent in it.
- **Autopilot marks a draft PR ready after a child's PASS verdict:** it served a child whose permission to mark it was denied, and a child in Bypass mode is denied nothing.
- **A cloud Autopilot:** no session runs in the cloud.
- **Shape over issue comments:** discuss and slice are questions and yes gates, so an unattended run saves no work and needs a comment protocol, a waiting status and an event trigger.
- **One hourly run per sub-issue:** an umbrella would take days.
- **Parallel children:** sub-issues touch the same `plugin.json` and skill files, and execute never merges the feature branch into a sub-issue branch.
- **A bare `/engineering:execute` that picks the first ready issue:** a schedule's prompt holds one command, and the orchestration then lives in execute.
- **One persistent Autopilot agent:** it needs a manual start, must survive forever and compacts over months, while a fresh agent reads every fact from the service.
- **Polling children:** Paseo wakes the run when a child's turn ends.
- **A claim label on the issue:** it copies Paseo's list of agents and goes stale when a child dies before its PR, which needs a repair step.
- **A child that follows the skill file from the checkout when its typed prompt did not load:** it works only in the plugin's own repo, and it bypasses `$ARGUMENTS`, the injected rules and `allowed-tools`.
- **One model for every phase:** execute is nearly all the tokens, and a sized sub-issue does not need the strongest model.
- **The grader inherits its agent's model:** the same model then writes and grades the code before an unattended merge.
- **The run on Sonnet:** leading other agents and answering their questions is the work the strongest model is best at.
- **A second execute child on a stronger model after a failure:** no PR has failed verify twice.
- **A backstop schedule for each typed run:** a second schedule to create, find and delete.
- **A feature-branch check in Autopilot:** execute already stops when the umbrella has no linked feature branch.

## Consequences
- The user shapes requests in discuss and reviews PRs into `main`. Everything between runs unattended, and the plugin still works without Autopilot.
- A sub-issue PR reaches the feature branch with no human review. The review happens on the final PR, which gathers every deviation and every answer Autopilot gave.
- A child that needs a human waits for the user, and the issue's comment names the agent to open.
- The schedule starts an agent every hour, which costs tokens even when the run finds nothing to do.
- The schedule is created from a run in an agent in Bypass mode, after the user's yes.
- A run that waits on a child whose turn failed stays until the user archives it, and each later hourly run starts no second child for that issue.
- A sub-issue is built on Sonnet and graded on Opus. A sub-issue that needs the strongest model to build is run by hand with `/engineering:execute #<n>` in an agent on that model.
- The plugin must be installed on the Paseo host, and children run in Bypass mode with no permission prompt.
- A plugin bug that a child hits ends as a stopped issue with one comment, and becomes a new issue, not a silent retry loop.
