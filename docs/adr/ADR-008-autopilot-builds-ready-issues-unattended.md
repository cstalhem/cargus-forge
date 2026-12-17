---
adr: 008
title: Autopilot builds ready issues in a run you start
status: active
---

# ADR-008: Autopilot builds ready issues in a run you start

- **Decision:** Autopilot is a run that the user types in a Paseo agent: it builds each ready issue in a child agent, merges each sub-issue PR at the commit that verify passed, starts an Opus child that fixes a PR which conflicts, asks the user in its own chat when it needs them, and stays until the user archives it. `/engineering:autopilot #<u>` builds only umbrella issue #<u>.
- **Builds on:** [ADR-001](ADR-001-github-is-the-work-state-store.md), [ADR-004](ADR-004-skills-load-on-demand-scripts-fetch-facts.md), [ADR-006](ADR-006-engineering-runs-in-paseo-agents.md)
- **Source:** [#224](https://github.com/cstalhem/cargus-forge/issues/224), [#262](https://github.com/cstalhem/cargus-forge/issues/262), [#265](https://github.com/cstalhem/cargus-forge/issues/265), [#368](https://github.com/cstalhem/cargus-forge/issues/368), [#367](https://github.com/cstalhem/cargus-forge/issues/367), [#404](https://github.com/cstalhem/cargus-forge/issues/404), [#501](https://github.com/cstalhem/cargus-forge/issues/501), [#531](https://github.com/cstalhem/cargus-forge/issues/531)

## Details
- **Shape stays with the user.** Autopilot runs neither discuss nor slice, and leaves requests alone. It starts at a ready issue, one with a `## Scenarios` section and no open blocker, and ends at a PR into `main`: a single issue's PR or a final PR, which the user reviews and merges. The exception is the fix sub-issues of an anneal, which [ADR-010](ADR-010-anneal-shapes-fixes-without-discuss.md) covers: anneal writes them as ready issues without discuss.
- **A typed skill, and the one Autopilot.** `autopilot` has `disable-model-invocation: true`, so it costs no context until typed ([ADR-004](ADR-004-skills-load-on-demand-scripts-fetch-facts.md)). It loads each Paseo tool through `ToolSearch` where a step first needs it and passes only the fields of the loaded schema, so an agent whose tool does not load stops there.
- **A run is one agent.** It is the turn in which the skill is typed and each later turn that Paseo starts in the same agent. `create_agent` and `send_agent_prompt` leave `notifyOnFinish` on, so Paseo starts a turn in the run when the turn of a child that it started or answered ends, fails, needs a permission, or when the child is closed. That turn fetches the facts again and takes the steps again. Autopilot never polls a child.
- **Bypass mode.** Every child runs in Paseo's Bypass mode, `bypassPermissions`, because no one answers a permission prompt unattended. A child's mode is set by name in `create_agent`. That a child in Bypass mode loads a typed skill, as a child in Auto mode does, is an unchecked assumption (#501 D13).
- **No state of its own.** Each turn reads the facts: Paseo's agents and pending requests, and each issue's and PR's status through `status.sh` and GitHub ([ADR-001](ADR-001-github-is-the-work-state-store.md)). A child's claim on an issue is its entry in Paseo's list of agents: not archived, titled `execute #<n>`, `fix #<n>` or `ship #<u>`, with the label `repo` that names the repo, whatever its status, also while it waits for the user. Autopilot keeps no copy. The answer count is in the child's own messages, and the run's chat records what it asked, which nothing reads back.
- **Order and children.** "Blocked by" links are the only order, and issues that do not block each other may be built side by side; no rule builds an umbrella's sub-issues one at a time. Each child gets a workspace from `create_workspace`, a worktree branched off `origin/main`, and is started in it with `create_agent`. Its only message is the typed `/engineering:execute #<n>` or `/engineering:ship #<u>`, so execute keeps its required argument and `disable-model-invocation`. A child is working when Paseo reports it as running or initializing and it has no pending request.
- **A child's last reply is its report.** Autopilot sends a child no report instruction. execute and ship open their last reply with `<title>: stopped on a question` or `<title>: stopped: <reason>` when they stop, in every session, and with neither line when a turn only ends, such as on execute's CI wait ([ADR-006](ADR-006-engineering-runs-in-paseo-agents.md)). Autopilot answers the first, hands the second off, and does nothing for a turn that ended with neither line: that child keeps its claim. A child that Paseo reports as failed or closed is handed off.
- **The plugin on the host.** A child loads the engineering plugin from the host's installed copy, never from the checkout's skill files. A run checks `claude plugin list` before it starts a child.
- **Answers.** Autopilot answers a child with the child's recommended answer, or with the answer that changes no scenario and no decision of the issue, at most three times. Each answer goes through the child's pending request, when one is listed, with `respond_to_permission`, and through a message that starts with `Autopilot: answer <k> of 3`. execute records each answer under the PR's `## Deviations` as `Autopilot: <question> → <answer>, because <why>`, and ship gathers those lines into the final PR, so the user reads them at review.
- **Merges.** Autopilot squash-merges a sub-issue PR only at the commit of verify's newest PASS, passed to the merge call as `sha`, so GitHub refuses a PR with a newer commit ([ADR-002](ADR-002-feature-branch-per-umbrella.md)). With no verdict for the PR's latest commit it asks the PR's child to run verify again. It merges no single-issue PR and no final PR. execute, verify and ship merge nothing, so a Build skill run by hand changes nothing about who merges.
- **Conflicts.** A merge that GitHub refuses because of a conflict starts a child `fix #<n>` on the one Opus model that Paseo's model list does not mark as legacy, in the workspace of the child that built the PR, or in a new workspace when that one is gone. It runs execute, so Autopilot reads its stop lines as execute writes them. There is one fix child for each issue: a later conflict on the same PR sends it the typed command again once it is no longer working. A fix child's question goes to the user with no automatic answer, because a stronger model decides how two changes fit together.
- **Hand-offs.** A hand-off is a message in the run's own chat: a child that asks a fourth question after three answers, a fix child's question, a child that stopped for another reason or that Paseo reports as failed or closed, and a merge that GitHub refuses for a reason other than a conflict or a newer commit. A hand-off stops only the child or the PR it names: the run goes on in the same turn with the other children, merges, the final PR and the next issue. It is written once, and only the user's reply that names the child, which goes to that child, clears it. A single issue's PR or a final PR that is ready for review is one line in the chat. Autopilot posts no comment on GitHub.
- **Models.** The run is on Fable, set by the skill's `model` line. Every execute and ship child runs on the one Sonnet model that Paseo's model list does not mark as legacy, and a fix child on the one Opus model, and a run starts no child when the list holds none or more than one. verify's grading agent is a fresh Opus agent: it grades a build written on Sonnet and a fix written on Opus, and is never the agent that wrote the code. No part sets an effort level.
- **The end of a run.** A turn ends and the run stays in its agent, so that Paseo can wake it, and it archives nothing: the one archive is the new workspace of a child that could not be started. It reads, proposes and creates no Paseo schedule.
- **A lost wake is not backed up.** The run rests on the unchecked assumption that Paseo wakes it when a child that waited for CI ends its turn (#531 D17). If it does not, the run sits idle until the user sends it a message.
- **One umbrella issue, typed.** `/engineering:autopilot #<u>` builds only umbrella issue #<u>: only that umbrella's children, merges, final PR, ship and execute are in scope. The skill's line `Umbrella issue: $ARGUMENTS` carries the argument; it is input, not state. An argument that is not an open umbrella issue with sub-issues stops the run.
- **The next real run is the test:** a `fix #<n>` child on Opus settles a real conflict, verify passes the result, and Autopilot merges it at the checked commit with no restart by hand (#531 D18).

## Rejected alternatives
- **An hourly schedule that starts a fresh agent:** no schedule was ever created and every run was typed, and each fresh run would tell the user again about every child that waits.
- **A run that archives itself when it waits on no child:** in three runs it called the archive each time a child needed the user, who then kept working in that chat.
- **A hand-off as one comment on the issue or the PR:** the user wants to be asked where they work, and the comment released the child's claim, so a run started the same child again.
- **A hand-off that ends the run's turn:** it left ready PRs unmerged and the next issue unstarted until the user typed something.
- **Building an umbrella's sub-issues one at a time:** issues that do not block each other may be built side by side.
- **The child that built the PR fixes its conflict:** a stronger model decides how two changes fit together.
- **The fix as a prompt written out in Autopilot's skill:** it repeats execute's checks and verify steps.
- **The fix child on Fable, to keep a different model for every grade:** Opus was chosen, and a fix joins two changes that each passed a grader of another model.
- **A Sonnet grader for fixes only:** verify cannot tell a fix from a build.
- **A timer that wakes a run whose wake was lost:** no wake was lost in three runs.
- **An Autopilot for T3 Code beside the Paseo one** (the `autopilot-t3` skill, replaced by #501 D1): every shared step is written twice.
- **A second, queued message that tells each child how to report** (tried on T3 Code): in Paseo it adds a turn, and every turn wakes Autopilot.
- **A system prompt that sets the child's report wording:** a test child did not follow it.
- **Children in "Always ask" mode:** the skill does not load.
- **Autopilot marks a draft PR ready after a child's PASS verdict:** it served a child whose permission to mark it was denied, and a child in Bypass mode is denied nothing.
- **A cloud Autopilot:** no session runs in the cloud.
- **Shape over issue comments:** discuss and slice are questions and yes gates, so an unattended run saves no work and needs a comment protocol, a waiting status and an event trigger.
- **A bare `/engineering:execute` that picks the first ready issue:** the orchestration then lives in execute.
- **Polling children:** Paseo wakes the run when a child's turn ends.
- **A claim label on the issue:** it copies Paseo's list of agents and goes stale when a child dies before its PR, which needs a repair step.
- **A child that follows the skill file from the checkout when its typed prompt did not load:** it works only in the plugin's own repo, and it bypasses `$ARGUMENTS`, the injected rules and `allowed-tools`.
- **One model for every phase:** execute is nearly all the tokens, and a sized sub-issue does not need the strongest model.
- **The grader inherits its agent's model:** the same model then writes and grades the code before an unattended merge. A fix written on Opus is graded by a fresh Opus agent, so the rule is that the grader is never the agent that wrote the code.
- **The run on Sonnet:** leading other agents and answering their questions is the work the strongest model is best at.
- **A second execute child on a stronger model after a failure:** no PR has failed verify twice.
- **A feature-branch check in Autopilot:** execute already stops when the umbrella has no linked feature branch.

## Consequences
- The user shapes requests in discuss and reviews PRs into `main`. Everything between runs unattended, and the plugin still works without Autopilot.
- A sub-issue PR reaches the feature branch with no human review. The review happens on the final PR, which gathers every deviation and every answer Autopilot gave.
- A child that needs a human waits for the user, and the run's chat names the agent to open.
- A run that waits on a child whose turn failed stays until the user archives it, and starts no second child for that issue.
- A sub-issue is built on Sonnet and graded on Opus, and a conflict's fix is written and graded on Opus by two different agents. A sub-issue that needs the strongest model to build is run by hand with `/engineering:execute #<n>` in an agent on that model.
- The plugin must be installed on the Paseo host, and children run in Bypass mode with no permission prompt.
- A plugin bug that a child hits ends as a hand-off in the chat, and becomes a new issue, not a silent retry loop.
