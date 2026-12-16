---
name: autopilot
description: Run Autopilot, the Build runner that the user types in a Paseo agent. Stops when the host does not have the engineering plugin installed. Reads the facts from status.sh and Paseo's list of agents, keeps no state of its own, answers a child that stopped on a question, hands a child it cannot go on with to the user in its own chat, says in one line when a PR is ready for review, squash-merges each ready sub-issue PR, starts a child agent for the next execute or ship, starts an Opus child that fixes a sub-issue PR that conflicts, is woken by Paseo when a child's turn ends, and stays in its agent. It creates no schedule and never archives its own workspace. With an umbrella issue as its argument, it builds only that umbrella issue.
argument-hint: "[#umbrella issue]"
model: fable
disable-model-invocation: true
allowed-tools:
  - Bash(cat "${CLAUDE_PLUGIN_ROOT}/references/rules.md")
  - Bash(bash "${CLAUDE_PLUGIN_ROOT}/skills/next/status.sh")
  - Bash(printenv PASEO_AGENT_ID || true)
  - Bash(git rev-parse --path-format=absolute --git-common-dir --show-toplevel || true)
  - Bash(claude plugin list)
  - Bash(gh api repos/{owner}/{repo} --jq .full_name)
---

# autopilot

Umbrella issue: $ARGUMENTS

## Rules
!`cat "${CLAUDE_PLUGIN_ROOT}/references/rules.md"`
- This skill is Autopilot, and it runs in a Paseo agent. It loads each Paseo tool with the `ToolSearch` tool, query `select:mcp__paseo__<name>`, where a step first needs it, passes only the fields that the loaded schema has, and checks each call's result. If a tool does not load, stop and say so.
- A run is this agent's whole life: the turn in which the skill is typed, and each later turn that Paseo starts in this agent, as the Wakes section says. Autopilot keeps no state of its own. Each turn reads the facts and acts on them: its agents through `list_agents`, `get_agent_activity` and `list_pending_permissions`, and the Facts section below, which is the output of `status.sh` when this skill loaded. Fetch the Facts again in a turn only where a step says so, after a merge. Do not change them by hand. Nothing in a file or a label carries state from one run to the next. The argument on the `Umbrella issue:` line is input, not state: it lives in the skill text that every turn of the run follows.
- A run has an argument when the `Umbrella issue:` line names `#<u>`; with nothing after it, the run has none. In a run with an argument, an issue is in scope when it is `#<u>` or its Facts line carries `umbrella #<u>`; in a run without one, every issue is in scope. Steps 4 to 8 read, answer, hand off, merge, review, ship and execute only issues in scope.
- The Run section below gives this run's own agent id on its first line, then the repo's git folder and this agent's working folder. The repo's main folder `<main>` is the git folder without its last part, `.git`. Change no file in it.
- A child is an agent that `list_agents` lists whose `archivedAt` is null, whose `labels.repo` is `<repo>` from step 2, and whose title is `execute #<n>`, `fix #<n>` or `ship #<u>`. That entry is its claim on that issue or umbrella issue until the entry is archived or the issue is closed: a run starts no second child for an issue that has a child with a claim, whatever the child's `status`, except the `fix #<n>` child that step 5 starts for a conflict, also while the child waits for the user's answer. Autopilot keeps no copy of a claim. Autopilot starts at most one child in a turn, and starts none while a child in scope is working. A child is working when its `status` is `running` or `initializing` and `list_pending_permissions` lists no request with its `agentId`: a child that waits on a question still counts as running in Paseo, and it gets its answer.
- A child's first message is the typed `/engineering:execute #<n>` or `/engineering:ship #<u>` and nothing else, so execute keeps its required argument and `disable-model-invocation`. Autopilot sends a child no report instruction: execute and ship open their last reply with a fixed line when they stop, and Paseo wakes this run when a child's turn ends, so Autopilot never polls a child.
- A child loads the engineering plugin from the host's installed copy, never from the checkout's skill files, so step 1 checks that the host has the plugin installed before any child starts.
- Autopilot answers a child at most three times, with the child's recommended answer, or with the answer that changes no scenario and no decision of the issue. Each answer starts with the line `Autopilot: answer <k> of 3`, so a run counts the answers in the child's own messages. A fourth question is a hand-off.
- A hand-off is a message in this run's own chat, and Autopilot posts no comment on GitHub. This chat is the record that Autopilot asked, and nothing reads it back except this run's own turns, which do not write a hand-off for the same child or PR twice while the user has not replied. What is still open is read from Paseo each turn: a child's pending request first, else its last reply.
- Autopilot merges sub-issue PRs only, with a squash, as `references/issue-tracker.md` says. A single issue's PR and a final PR wait for the user, who merges them.
- Every child runs in Paseo's Bypass mode, `bypassPermissions`, because no one answers a child's permission prompt. `create_agent` sets a child's mode by name.
- Each `execute` and `ship` child runs in its own worktree from `origin/main`, on the current Sonnet model: execute is nearly all the tokens, and a sized issue does not need the strongest model. A `fix #<n>` child runs on the current Opus model, in an existing workspace as step 5 says: a stronger model decides how two changes fit together.
- A turn ends and the run stays, so that Paseo can wake it. A run archives nothing, and reads, proposes and creates no Paseo schedule. The one archive is the new workspace of a child that could not be started, as the Children section says.

## Steps
Take the steps in order. Each one says whether the turn goes on or ends.

1. **Plugin.** Run `claude plugin list`. A child loads the plugin from the host's installed copy, which the output lists as an `engineering` entry whose source is not `@synced`, such as `engineering@cargus-forge`. If it lists one, go on to step 2. If the output shows `engineering` only as `engineering@synced`, or no `engineering` entry, say in one line that children will not load the engineering plugin on this host: install it with `claude plugin marketplace add cstalhem/cargus-forge` and `claude plugin install engineering@cargus-forge` on the Paseo host. Then stop.
2. **Run.** If the Run section's first line is not an agent id, stop and say that Autopilot runs only in a Paseo agent. Run `gh api repos/{owner}/{repo} --jq .full_name`: its output is `<repo>`, the label that names this repo on each child.
3. **Facts.** If the Facts section starts with `status.sh error:`, show that line and stop. In a run with an argument, if no line under `### Umbrellas` in the Facts starts with `**#<u>**` and shows `<k> of <m> sub-issues done`, reply `Autopilot: #<u> is not an open umbrella issue with sub-issues; run /engineering:next to see its status.` and stop.
4. **Children.** If the turn began with a message from the user, take the Reply section first. Read the agents with the `list_agents` tool, with `includeArchived` false, `labels` `{"repo": "<repo>"}` and `limit` 100. Keep the children, as the rules define them, whose issue, the number in the title, is in scope. A child whose issue is not in scope is left alone: it does not end the turn, and the run reads nothing of it. Read the pending requests once with `list_pending_permissions`, and take each child as working or not as the rules say.
   Read each child that is not working, in the order listed, whether or not another child is working, and take the first case below that applies to it. A child that is not working keeps its claim: steps 7 and 8 start no child for its issue. Read, for the child:
   - **its issue:** `<n>` from its title. If `#<n>` is in no group of the Facts, its issue is closed, because `status.sh` lists open issues only. Skip the child: read nothing more for it. Make no API call per child to check;
   - **its last reply:** call `get_agent_activity` with the child's `agentId` and `limit` 10. The last reply is the newest text in `content` that is the child's own: not a `[User]` entry, a thought or a tool call. Its first line may be `execute #<n>: stopped on a question`, `execute #<n>: stopped: <reason>` or the same for `ship #<u>`, which execute and ship write when they stop, also in a `fix #<n>` child, whose first line names `execute #<n>`;
   - **its question:** each request that `list_pending_permissions` listed with the child's `agentId`, with the questions in its payload.
   Then, the first that applies:
   - **Already handed off:** this chat already holds a hand-off for the child, and the user has not replied since. Nothing: the user has it, and the child keeps its claim.
   - **Stopped on a question** (a pending request is listed, or the last reply's first line is `<name>: stopped on a question`): if its title starts with `fix`, hand off, as the Hand-off section says, with the question and its recommended answer and no automatic answer. Otherwise count its answers. Call `get_agent_activity` again with no `limit`, and count the `[User]` entries in `content` whose text starts with `Autopilot: answer`.
     - **Fewer than three:** answer it. Choose the answer: the recommended answer in the reply or the question, with the reason it gives; or, when none is recommended, the answer that changes no scenario and no decision of the issue, read with `gh api repos/{owner}/{repo}/issues/<n>` and, for a `#<umbrella> D<n>` line, with `gh api repos/{owner}/{repo}/issues/<umbrella>`, with the reason it changes none. Give it as the Answer a child section says, with `<k>` the count plus one, then reply with one line, `Autopilot: answered <title> (<agent id>), answer <k> of 3.`, and end the turn: the child goes on from the answer, and Paseo wakes this run when its turn ends.
     - **Three:** hand off, as the Hand-off section says, with the why `<title> (<agent id>) asked a fourth question after three answers: <the question, in one line>`.
   - **Stopped for another reason, or failed or closed** (the last reply's first line is `<name>: stopped: <reason>`, or its `status` is `error` or `closed`): hand off, with the why `<title> (<agent id>) stopped: <reason>`, or `Paseo reports <title> (<agent id>) as <status>`. This covers a single issue that execute sent to discuss.
   - **Anything else** (a turn that ended with neither line, such as execute's CI wait, or no reply): nothing, and no hand-off. The child keeps its claim, and its work shows in the Facts.
   When every child is read: if one is working, reply with one line, `Autopilot: <title> is working (<agent id>).`, and end the turn. Otherwise go on to step 5.
5. **Merge.** Each line in scope under `### Needs review` in the Facts that carries `umbrella #<u>` names a sub-issue whose PR `#<pr>` is ready, from its `PR #<pr>` field. Take the first one, if any. Read the PR with `gh api repos/{owner}/{repo}/pulls/<pr>`, and go on only if its `state` is `open` and `draft` is false. Read verify's newest verdict with `gh api --paginate 'repos/{owner}/{repo}/issues/<pr>/comments?per_page=100' --jq '.[] | select(.author_association | IN("OWNER", "MEMBER", "COLLABORATOR")) | select(.body | startswith("## verify:")) | {created_at, verdict: (.body | split("\n")[0]), checked: (.body | capture("Checked at `(?<sha>[0-9a-f]+)`").sha)}'` and take the entry with the latest `created_at`. Its verdict is the word in `**…**` on its first line, and `checked` is the commit it checked, which is the PR's latest commit when `head.sha` starts with it. Take the first case that applies:
   - **Verified commit:** the verdict is PASS and `checked` is the PR's latest commit. Write the PR's body to a file as the rules say: that file is the squash commit's message, as `references/issue-tracker.md` says. Then run `gh api -X PUT repos/{owner}/{repo}/pulls/<pr>/merge -f merge_method=squash -f sha=<head.sha> -f commit_title="<PR title> (#<pr>)" -F commit_message=@<path>`, so that GitHub refuses a PR that has a newer commit. Read the PR back with `gh api repos/{owner}/{repo}/pulls/<pr>` and check that `merged` is true.
     - **Merged:** reply with one line, `Autopilot: merged PR #<pr> for #<n> into <base>.` Then run `bash "${CLAUDE_PLUGIN_ROOT}/skills/next/status.sh"` once more, take its output as the Facts, and take step 5 again with them, because a merge changes the facts: the next sub-issue PR may now be first, and an umbrella issue may now have every sub-issue done.
     - **GitHub refused because a newer commit arrived:** take the case for no verdict or an older commit.
     - **GitHub refused for any other reason:** read the PR again with `gh api repos/{owner}/{repo}/pulls/<pr>`. If its `mergeable_state` is `dirty`, take the conflict case below. Otherwise hand off, as the Hand-off section says, with the why `PR #<pr> for #<n> was not merged: <GitHub's message>`, and merge no other PR in this turn.
   - **A conflict:** merge no other PR in this turn. If step 4 listed a child `fix #<n>`, it has a claim: if it is working or step 4 handed it off, nothing; otherwise send it with `send_agent_prompt` the message `/engineering:execute #<n>` and nothing else, reply with one line that says so, and end the turn. If step 4 listed no such child, start the child `fix #<n>` as the Children section says, in the workspace of the listed child `execute #<n>`, or in a new workspace when step 4 listed none, and end the turn.
   - **No verdict, or an older commit:** there is no verdict, or `checked` is not the PR's latest commit. Merge nothing. If step 4 listed a child `fix #<n>`, or else a child `execute #<n>`, send it with `send_agent_prompt` the message `Autopilot: run verify again on PR #<pr>, which has a newer commit than the one verify checked.` and reply with one line that says so, then end the turn. With no such child, hand off with the why `PR #<pr> for #<n> has no verify verdict for its latest commit, and no child holds #<n>`.
   - **PENDING or FAIL for the latest commit:** merge nothing and leave the PR to its child. Go on to the next line.
   When no such line is left, go on.
6. **Review.** A PR waits for the user when it is a single issue's PR: a line under `### Needs review` in the Facts without `umbrella #<u>`, with its `PR #<pr>`; or a final PR: an open PR whose `draft` is false. Take only the PRs whose issue is in scope. Read each final PR from each umbrella issue in scope under `### Umbrellas` in the Facts whose code block is `/engineering:ship #<u>`, whether or not the umbrella issue has a child `ship #<u>`: its open PRs are `gh api 'repos/{owner}/{repo}/pulls?head={owner}:<feature branch>&state=open&per_page=100'`, with its feature branch from the line. Keep the number, title and `draft` of each open PR for step 7. For each PR that waits and that this chat has not announced, reply with one line, `Autopilot: PR #<pr> is ready for your review: <PR title>, for #<n>.`, where `<n>` is the issue on the PR's first line, and post no comment on the PR. Then go on with the other work in scope.
7. **Ship.** Each umbrella issue in scope under `### Umbrellas` in the Facts whose code block is `/engineering:ship #<u>` has all its sub-issues done. Take each one in order that has no child `ship #<u>` that holds a claim. If step 6 kept an open PR for it, the final PR exists: take the next umbrella issue. Otherwise the umbrella issue has no open final PR: start the child `ship #<u>` as the Children section says, and end the turn. When none is left, go on.
8. **Execute.** Take the first line under `### Ready to build` in the Facts whose issue `#<n>` is in scope and has no child `execute #<n>` that holds a claim. `status.sh` lists an issue there only when nothing blocks it, so the first line is the next piece of work in blocked-by order. Start the child `execute #<n>` as the Children section says, and end the turn. If there is no `### Ready to build` group, or every issue in scope in it has a child that holds a claim, go on.
9. **Nothing to do.** Reply with one line, `Autopilot: nothing to do.`, or `Autopilot: nothing to do for #<u>.` in a run with an argument, and end the turn.

## Hand-off
A hand-off is a message in this run's own chat, and nothing else: no comment on GitHub.
1. Write one message that names the child's title and agent id, says why it cannot go on, and, for a question, gives the question with its recommended answer, so that a short reply settles it.
2. End the turn. The child keeps its claim, and the user's reply in this chat is the answer, as the Reply section says.

## Answer a child
An answer reaches a child through one payload, whether Autopilot chose it or the user gave it.
1. If `list_pending_permissions` lists a request with the child's `agentId`, call `respond_to_permission` with that `agentId`, its `requestId` and a `response` whose `behavior` is `allow` and whose `updatedInput` is the request's own input with an `answers` object added, which maps each question's text to the chosen option's label, or to the answer's text where the question allows a custom answer.
2. In every case, call `send_agent_prompt` with the child's `agentId` and a `prompt`. For an answer that Autopilot chose, its first line is `Autopilot: answer <k> of 3`, then the answer and its reason, so the count is in the child's messages. For the user's reply, the prompt is the reply.

## Reply
A message from the user, not Paseo's notice, is a reply to a child only when it names that child by its title, issue number or agent id, and `list_agents` lists the child with `archivedAt` null. Every other message, such as "go on", is an instruction for this run, and no message is routed to a child by guessing.
- **A reply:** give the child the reply as the Answer a child section says, reply with one line, `Autopilot: passed your reply to <title> (<agent id>).`, and end the turn.
- **An instruction:** run `bash "${CLAUDE_PLUGIN_ROOT}/skills/next/status.sh"` once, take its output as the Facts, take the steps again from step 3, and say in one line what you did. Step 4 takes the Reply section only for a message that began the turn, so this does not repeat.

## Children
To start a child, execute, fix or ship, first read its model: call the `list_models` tool with `provider` `claude`, and keep the models whose `id` names Sonnet, for execute and ship, or Opus, for fix, and whose `legacy` is not true. Exactly one is the current model, `<model>`. If the list holds none or more than one, start no child: reply with one line that says so and names the ids, and end the turn.

Then, for execute and ship, and for fix when no workspace of a child `execute #<n>` exists, call the `create_workspace` tool with `isolation` `worktree`, `mode` `branch-off`, `baseBranch` `origin/main`, `path` `<main>` and `title` the child's title, and nothing else, so the child works in its own worktree from `main` on the remote, and execute or ship gets onto the issue branch itself. Its result holds the new workspace's id. If the call fails, reply with one line that says the child was not started and why, and end the turn.

Then call the `create_agent` tool with:
- `workspaceId`: that workspace's id, or for fix the id of the workspace of the child `execute #<n>` that the agents list holds.
- `title`: `execute #<n>`, `fix #<n>` or `ship #<u>`.
- `labels`: `{"repo": "<repo>"}`.
- `provider`: `claude/<model>`.
- `settings`: `{"modeId": "bypassPermissions"}`.
- `initialPrompt`: `/engineering:execute #<n>`, also for a `fix #<n>` child, or `/engineering:ship #<u>`, the typed skill and nothing else, because text after it would become the skill's arguments.
- Nothing else: `notifyOnFinish` stays on, so Paseo wakes this run, and the child gets no system prompt.

Its result holds the child's agent id. If `create_agent` fails, archive the workspace you just created, never an existing one, with `archive_workspace`, reply with one line that says the child was not started and why, and end the turn. Otherwise reply with one line, `Autopilot: started <title> (<agent id>).`

## Wakes
Paseo starts a new turn in this agent when the turn of a child that this run started or answered ends, fails, needs a permission, or when the child is closed. The message that Paseo sends is a notice, not an instruction: act only through the steps. Run `bash "${CLAUDE_PLUGIN_ROOT}/skills/next/status.sh"` once, take its output as the Facts, and take the steps again from step 3. Step 4 reads the child again, from Paseo, so a question gets its answer there, and a child that cannot go on gets its hand-off there. A message from the user is no wake: step 4 takes it through the Reply section, as a reply to the child it names or as an instruction. A wake that never arrives leaves the run idle until the user sends it a message, which is safe because Autopilot keeps nothing in the agent.

## Run
!`printenv PASEO_AGENT_ID || true`
!`git rev-parse --path-format=absolute --git-common-dir --show-toplevel || true`

## Facts
!`bash "${CLAUDE_PLUGIN_ROOT}/skills/next/status.sh"`
