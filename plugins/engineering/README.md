# Engineering

Set up a repo for the plugin, turn a request into GitHub issues, build each one into a verified pull request, let Autopilot build ready issues unattended, have agents study the whole repo for simplifications with anneal, delete code comments with delete-comment, and see where each issue stands: setup, discuss, slice, execute, verify, ship, next, autopilot, anneal, delete-comment.

The plugin keeps its record of the work in GitHub: issues, branches and pull requests. discuss and slice write issues only after your yes. You merge every PR into `main` yourself; when you type [Autopilot](#autopilot), it merges sub-issue PRs into their feature branch for you. The skills run in Paseo agents.

## Requirements

- A git repo with a GitHub remote, and `main` as its default branch.
- `gh` installed and authenticated with access to that repo. The skills run in Paseo agents and reach GitHub through `gh`.
- Squash merge allowed on the repo. Every PR is squash-merged.
- For discuss's Critic: the Codex provider available in Paseo, with the model `gpt-6.3-astra`. Without it, discuss shows each round without a Critic's read and says so.

## Setup

Install the plugin from this repo's marketplace:

```
/plugin install engineering --marketplace cstalhem/cargus-forge
```

Then run `/engineering:setup` once per repo, from its top folder. Plugin updates reach the repo without a re-run, because the plugin's own rules stay in the plugin.

- It shows each sub-issue it proposes, then what is for you to do, on one screen, then asks numbered questions, each with a recommended answer. Answer `yes` to accept them all, `yes, except 2, 4` to decline some, or `no` to decline them all.
- In a repo with no code, it starts no agent, and proposes two sub-issues: the repo profile, `docs/agents/commands.md`, and the close-sub-issue workflow, which closes a sub-issue as soon as its PR merges into the feature branch. The plugin takes `main` as the default branch, so the profile does not record it.
- In a repo with code, it also starts one Opus agent for the repo profile, in one message with the agent of any other area. The agent reads the repo's manifests, CI workflows and docs, proposes the rows of `docs/agents/commands.md`, and runs each command that it proposes as a pre-PR check. The profile sub-issue holds the whole table when the file is missing, or the rows that the file lacks. A command that fails on the current tree gets a row that is not a pre-PR check, and the umbrella lists the command and its failure under "For you to do".
- In a repo with code and no ADR anywhere, it also starts one Opus agent for ADRs. The agent reads the repo's docs, commit messages, PRs and issues for a decision whose reason and one rejected alternative are written down. The ADR sub-issue holds each such decision as an `ADR` decision that names its source, and also moves the ADRs of an ADR folder outside `docs/adr/` into `docs/adr/` in the plugin's format.
- In a repo with code and no glossary anywhere, it also starts one Opus agent for the glossary. The agent reads the repo's code, docs and tests for the names of its own concepts and proposes the domain terms that an agent would get wrong without an entry. The glossary sub-issue holds each proposed term as a `Term` decision with a file that uses it, and also moves the terms of a glossary outside `docs/glossary.md` into `docs/glossary.md` in the plugin's format.
- In a repo with code, it also starts one Opus agent for rules, also when the repo already has rules. The agent reads the repo alone, with no web page, and proposes rules for `.claude/rules/` that two places in the repo show, or that move a guideline out of the repo's `CLAUDE.md`, `AGENTS.md` or `CONTRIBUTING.md`. It reads the existing rules only so that it proposes no copy, and setup judges none of them: an anneal does. The rules sub-issue holds each rule as a scenario of the rule file. It drops a proposal that one command can check, because only the profile agent finds and runs the repo's checks, and a proposal that an existing rule or doc already says. A second sub-issue holds each line of `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md` or the PR template that conflicts with the plugin's contract, such as another merge style or branch name, with the change that makes it agree.
- After your yes, it writes one setup umbrella issue, its feature branch and one sub-issue for each proposal you accepted, all on GitHub. It changes no file in the repo: you or Autopilot build each sub-issue with execute, and its PR writes the file.
- Where the repo differs from the plugin's process, such as a repo setting that is off, setup lists it under "For you to do" in the umbrella's Design and still writes the umbrella. It changes no setting.
- While a setup umbrella is open, setup names it and writes nothing.

## Commands

| Command | What it does |
|---|---|
| `/engineering:setup` | Writes a setup umbrella issue, its feature branch and one sub-issue for each step that the repo needs before the plugin works in it, after your yes, and changes no file in the repo. Runs on Fable for the turn it is typed in. |
| `/engineering:discuss <request or #issue>` | Shapes a request into one issue through question rounds: a single issue if it passes the size test, or an umbrella issue if it does not. The turn discuss is typed in runs on Fable, and it covers loading, reading the code and writing the challenge round; the turns after it, which change each round by the Critic's answer and write the later rounds, run on the session's model, and starting the session with `/model fable` keeps all of discuss on Fable. Before it shows a round, a Critic, a Paseo agent on Codex's GPT-6.3-Astra, reads it against the owner profile, so a point the profile decides reaches you as a `Settled:` line that you can override, not as a question. |
| `/engineering:execute <#issue>` | Builds one issue on its branch test-first, one scenario at a time: it writes each scenario test, sees it fail for the right reason, then writes the code, and its PR body records each scenario test's red run or the reason a scenario has no test. It builds until the issue's verify command passes, then runs a reflect step that adds the rules and the checks that the work proved, in a draft PR it opens after its first commit. When it resumes a branch whose base has moved on, it puts a ready PR back to draft, takes the base in by merge, settles a conflict from the issue, the PR and the base's log or asks you when it cannot tell which side should win, and goes on from its checks with the PR body kept. |
| `/engineering:next` | Compares the open issues' bodies, statuses and links for shared files, conflicting goals and dependencies, and recommends one next command and why, with the order of the issues that relate. |
| `/engineering:ship <#umbrella issue>` | Takes an umbrella issue's feature branch to a ready final PR into `main`. |
| `/engineering:autopilot [#umbrella issue]` | Runs Autopilot in a Paseo agent: builds ready issues, and stays in its agent until you archive it. With the optional `#<umbrella issue>` argument, it builds only that umbrella issue. See [Autopilot](#autopilot). |
| `/engineering:anneal` | Has agents study the whole repo by area, and turns each confirmed finding into a fix sub-issue under one umbrella issue, or into a request. See [Anneal](#anneal). |
| `/engineering:delete-comment [path]` | Sorts each code comment under the path, or in the whole repo, deletes it, moves a real reason into an ADR, files a request for code that a comment excused, and lowers the repo's comment baseline. Leaves its changes uncommitted. |

Two more skills run only when another skill calls them:

- `slice` splits an umbrella issue into sub-issues and creates its feature branch. discuss calls it, and execute calls it on a sub-issue that turns out too big.
- `verify` grades a PR against its issue's scenarios, including each scenario's test record and the diff's fake-green moves, with a fresh-context grading agent on Opus, grades a `Diff` row that fails for a defect it can show in the changed lines, a behaviour change that nothing names or a change against a decision of the issue (that gap opens with `Needs you:`), rates the PR's merge risk from eight yes/no questions about the diff, sorts each finding into a gap, which fails the PR, or a note, which fails nothing and stays in its comment, and marks a passing PR ready. execute and ship call it.

An agent you start by hand fits Opus at its default effort, and Sonnet is enough for execute on a sized issue.

discuss and execute read `references/domain-model.md` in their Load step. It holds the format and the gate for the repo's domain terms in `docs/glossary.md`; what each skill does with a term is in its own SKILL.md. They also read `references/adr.md`, which holds the definition of the repo's ADRs in `docs/adr/`: when a decision earns one, its format, and when to edit an existing ADR instead of writing a new one. discuss records each ADR as an `ADR` decision in the issue, execute writes it, and verify grades it, each from its own SKILL.md.

discuss also reads the owner profile, `references/owner-profile.md`, which lists how the plugin's owner decides, as twelve numbered principles, and which answers always stay with the owner: taste, what they want and how big the scope is, facts from outside the repo, and the final yes. Before discuss shows a round, it starts a Critic, a fresh Paseo agent on Codex's GPT-6.3-Astra whose task is in `skills/discuss/briefs/critic.md`, and ends its turn; Paseo wakes discuss when the Critic has answered, and discuss then shows the round. When the Critic asks for a permission, discuss allows a request that only reads and denies any other. When the Critic cannot be started or gives no usable answer, such as in a session outside Paseo or on a host without the Codex provider, discuss shows the round as it stands and says so. The Critic settles each point the profile decides, challenges each recommendation the profile contradicts, and leaves the rest to you, in at most two passes for a round. The profile changes only through an issue and a PR.

execute, anneal and verify inject `references/repo-rules.md`, which defines once what a rule is, the rule test, when a rule goes, and when and how a rule gets a backing skill in `.claude/skills/`. It works in a repo with no rules, skills or glossary yet.

## Process overview

```mermaid
flowchart TD
  R([Request]) --> D[discuss]
  D --> T{Size test}
  T -- pass --> I[Single issue]
  T -- fail --> U[Umbrella issue] --> S[slice]
  S --> SI[Sub-issues + feature branch]
  I --> E[execute]
  SI --> E
  E --> V[verify]
  V -- fail --> E
  V -- pass --> M1[You merge the PR, or Autopilot merges a sub-issue PR]
  M1 -- single issue, into main --> C1([Issue closed])
  M1 -- sub-issue, into feature branch --> Q{All sub-issues merged?}
  Q -- no: next sub-issue --> E
  Q -- yes --> SH[ship]
  SH --> M2[You merge the final PR into main]
  M2 --> C2([Umbrella closed])
  E -. too big .-> S
```

**Shape** turns a request into issues. discuss asks questions until none is left, with a recommended answer for each. It then runs the size test: an issue fits one session when it delivers one behaviour, one verify command proves it, every file it changes can be named, and no design question is open. Work that passes becomes a single issue. Work that fails becomes an umbrella issue, which slice splits into sub-issues that each pass, on a feature branch.

**Build** takes one issue to a merged PR. execute opens a draft PR after its first commit and builds the issue on it. verify grades the PR against the issue's scenarios and marks it ready on a pass, and its comment opens with a merge risk level of low, medium or high, or "not judged" for a text-only change, which changes no verdict and no ready mark. A PASS comment shows only that heading, and a FAIL comment adds a `Needs you` line for each gap that needs you, and the gaps; the notes, the risk answers and the checks sit in one collapsed section. When verify fails a PR with a gap that opens with `Needs you:`, execute asks you that question at once and does not try to fix it. You review and merge a single issue's PR into `main`. A sub-issue's PR goes into the feature branch: you merge it, or Autopilot does when it is on. Once every sub-issue has merged, ship opens the final PR that takes the feature branch into `main`, and you review and merge that one.

**While CI is still running**, verify gives a PENDING verdict and keeps the PR a draft. execute then starts its CI wait: it watches the PR through Paseo and ends its turn, with no timer and no count. Paseo wakes the same agent when the checks finish, and execute calls verify again, so no one has to run it again and an Autopilot child keeps its claim on the issue. In a session where Paseo's PR watch cannot be loaded, execute stops and you run `/engineering:execute <#issue>` again once CI has finished.

Run `/engineering:next` at any point to see where things stand and what to run next. The process terms are defined in the [glossary](../../docs/glossary.md).

## Autopilot

Autopilot is the Build runner that you type. You shape requests in discuss and review PRs into `main`; Autopilot does everything between: it builds each ready issue and each sliced umbrella issue in child agents until a single issue's PR or the final PR is ready for your review. `/engineering:autopilot` runs it in a Paseo agent, on the always-on host that runs Paseo. It has no schedule and never archives its own workspace: you start each run by typing it, and the run stays until you archive it. Each child is an agent in its own worktree, and Paseo's own tools, which every Paseo agent can load, start the children, read them and wake the run when a child's turn ends.

### Preparing the host

1. Install Paseo and run it as a service, so the host keeps running while no one watches it.
2. Run `gh auth login` on the host as the user that runs Paseo, with access to the repo. The skills read and write GitHub through `gh api`.
3. Install the plugin on the host: `claude plugin marketplace add cstalhem/cargus-forge` and `claude plugin install engineering@cargus-forge`. Each run checks with `claude plugin list` that an installed copy is there, because a child agent loads the plugin from it, and stops with these two commands otherwise.
4. Add the repo as a Paseo project. Each child works in a worktree from `main` on the remote.

Then open an agent on the project in Bypass mode, and run `/engineering:autopilot`. The run reads, proposes and creates no Paseo schedule.

### What a run does

A run is one agent: the turn in which the skill is typed, and each later turn that Paseo starts in it when a child's turn ends. Each turn takes these steps in order, and ends when a step says so:

1. **Plugin.** The run checks with `claude plugin list` that an installed copy of the engineering plugin is on the host, as [Preparing the host](#preparing-the-host) says, and stops with those instructions otherwise.
2. **Children.** A child is an agent in Paseo's list of agents that is not archived, carries the label `repo` with this repo's name and is titled `execute #<n>`, `fix #<n>` or `ship #<u>`; that entry is its claim on the issue, and Autopilot keeps no copy. Each `execute` and `ship` child is started in its own worktree from `main` on the remote, on Sonnet, in Bypass mode, because no one answers a permission prompt unattended. Its only message is the typed `/engineering:execute #<n>` or `/engineering:ship #<u>`. A child keeps its claim while it waits for your answer, so the run starts no second child for its issue. While a child is working, the run starts nothing and ends its turn, but it first reads every other child, so a question from one child is handled in the turn that another child is working. When a child's turn ends, Paseo wakes the run, which reads the facts again and takes its steps again. execute and ship open their last reply with `<title>: stopped on a question` or `<title>: stopped: <reason>` when they stop, and the run reads that line: a child that stopped on a question, a `fix` child excepted, gets an answer, through its pending question in Paseo and a message that starts with `Autopilot: answer <k> of 3`: the child's recommended answer, or the answer that changes no scenario and no decision of the issue, at most three times. A child that stopped for another reason, or that Paseo reports as failed or closed, is handed off. A child whose turn ended with neither line, such as one in execute's CI wait, gets no hand-off and keeps its claim. execute records each answer in the PR under `## Deviations` as `Autopilot: <question> → <answer>, because <why>`, and ship gathers those lines into the final PR, so you read them at review.
3. **Merge.** Autopilot squash-merges each sub-issue PR that verify marked ready, one at a time, and reads back that it merged. It merges only at the commit that verify's newest PASS checked, which it passes to GitHub as the merge's `sha`: with no verdict for the PR's latest commit it asks the PR's child to run verify again, and a merge that GitHub refuses for any other reason than a conflict is a hand-off. A merge that GitHub refuses because of a conflict starts a child `fix #<n>`, on the one Opus model that Paseo's model list does not mark as legacy, in the workspace of the child that built the PR, or in a new workspace when that one is gone. Its only message is `/engineering:execute #<n>`: execute takes the base in, settles the conflict and calls verify, and the run merges at the new checked commit. A later conflict on the same PR sends that child the same command once it is not working. When a `fix` child stops on a question, the run hands the question to you with no automatic answer. A fresh Opus agent grades the fix, so no agent grades its own work. It merges nothing else: a single issue's PR and a final PR wait for you, and execute, verify and ship still merge nothing.
4. **Review.** A ready single-issue PR or final PR gets one line in the run's own chat and no comment on the PR, and the run goes on with the other work. Review runs before Ship and Execute, so a run says that a PR is ready before it starts the next child, and it reads the open final PR of every umbrella issue whose sub-issues are all done, whether or not the umbrella issue has a ship child.
5. **Ship.** When every sub-issue of an umbrella issue is done and Review found no open final PR for it, Autopilot starts a child `ship #<u>`.
6. **Execute.** When no child is working, Autopilot starts one child `execute #<n>` for the first issue under `### Ready to build` in `/engineering:next`'s report, so issues are built in blocked-by order, the only order there is. The child runs on the one Sonnet model that Paseo's model list does not mark as legacy, because execute is nearly all the tokens and a sized sub-issue does not need the strongest model. When the list holds none or more than one, the run starts no child and says so.

In short, Autopilot merges each ready sub-issue PR, says in its chat when a single-issue PR or final PR is ready, then starts ship, execute and fix children. A turn ends and the run stays in its agent, so that Paseo can wake it, and it never archives its own workspace. A missed wake leaves the run idle until you send it a message. Autopilot keeps no state of its own: Paseo's list of agents and `status.sh` are its record, and its own chat holds what it asked. It posts no comment on GitHub.

### Hand-offs

A hand-off is a message in the run's own chat, and Autopilot posts no comment on GitHub, so you answer where you already work. Only the child or the PR it names stops: in the same turn the run goes on to merge ready sub-issue PRs, say which PRs are ready and start the next child. `<title>` is the child's title and `<agent>` its agent id.

| Hand-off | What the message says |
|---|---|
| A child asks a fourth question after three answers | `<title> (<agent>)` asked a fourth question after three answers, with the question and its recommended answer |
| A `fix #<n>` child stops on a question | `<title> (<agent>)` asked, with the question and its recommended answer, and no automatic answer |
| A child stopped for another reason, such as execute sending a single issue back to discuss | `<title> (<agent>)` stopped, with the reason |
| Paseo reports a child as failed or closed | `<title> (<agent>)` is failed or closed, as Paseo reports it |

To answer a child, name it in your reply by its title, issue number or agent id, for example `execute #12: use option B`. The reply goes through the child's pending question when Paseo lists one, or as a message to the child. Every other message, such as "go on", is an instruction: the run reads the facts again and takes its steps again, which is also how you restart a run whose wake was lost. The run writes a hand-off for a child once: only a reply that names the child clears it, so "go on" does not make the run write it again. A ready single-issue PR or final PR is not a hand-off but one line in the chat, and the run goes on with the other work. You can also open the child in Paseo to see what it did, or fix the issue and run `/engineering:execute #<n>` yourself.

### Build one umbrella issue

`/engineering:autopilot #<umbrella issue>` builds that umbrella issue only, from its ready sub-issues to its final PR. Type it in an agent in Bypass mode. A run with the argument:

- stops with `Autopilot: #<u> is not an open umbrella issue with sub-issues; run /engineering:next to see its status.` when `/engineering:next` does not list `#<u>` under Umbrellas with its sub-issues done count;
- answers, hands off, merges, reviews, ships and executes only the umbrella issue and its sub-issues, and does not wait on a working child of another issue;
- replies `Autopilot: nothing to do for #<u>.` when nothing is left.

Paseo wakes the same agent when a child's turn ends, and that turn reads the argument from the skill text it already follows. If a wake is lost, the run stays idle until you send it a message.

## Anneal

An anneal makes the repo simpler for the next change, with the same behaviour for users. You start each one by hand with `/engineering:anneal`; a scheduled anneal is a later request, once hand-started runs have shown that its routes can be trusted. It asks no question, and changes no file in the repo: it writes only GitHub issues and one feature branch.

An anneal does this:

1. It stops unless `HEAD` is the same commit as `origin/main` after a fetch.
2. It reads `CLAUDE.md`, `.claude/rules/`, `docs/adr/`, `docs/glossary.md` and the repo's files, and picks at most six areas.
3. It starts one investigator on Opus for each area, in parallel. Each returns at most five findings: a title, `file:line`, the change, why it is simpler, and the rule that would have made the fix unneeded. Bold rewrites are welcome, and no alternative an ADR rejects is proposed.
4. It checks each finding with a fresh Sonnet agent that returns confirmed, corrected or refuted, and keeps a rule only when the code before the fix breaks it and the code after follows it.
5. It merges related findings and routes each one. A **fix** keeps behaviour the same, passes the size test and has a verify command that fails before the work. A **request** is any other confirmed finding, every bold rewrite included. A refuted finding is dropped.
6. It writes each request as an issue titled `Anneal <date> · <area>: <title>`, with no `## Scenarios`, for `/engineering:discuss` to shape. When at least one finding is a fix, it also writes an umbrella issue `Anneal <date>`, the feature branch `<umbrella>-anneal-<date>`, and one sub-issue for each fix, with its rule as a scenario.
7. It shows each URL, the count of findings for each area and route, and the next step.

Autopilot builds the umbrella issue like any other, with no discuss. You can also run `/engineering:execute` on its first sub-issue by hand. The final PR into `main` is your review of the whole anneal.

## Status

`/engineering:next` works out each open issue's status from its labels, body, links, branches and PRs. An open issue is a request that discuss has not shaped yet when it does not carry `engineering:shaped`, or carries `engineering:needs-discussion`, or when its author is not a trusted author (`author_association` OWNER, MEMBER or COLLABORATOR), whatever its labels and body say: discuss shapes it into a new issue that you write, and a PR or comment by anyone else gives `status.sh` and Autopilot no fact. A shaped issue's status then comes from its body, links, branches and PRs. A ready issue with an open blocker shows as blocked in `/engineering:next`. To recommend an order, it also reads a filtered copy of each open issue's body from `bodies.sh`: the `## What it delivers` and `## Files` sections, or the `## Goal` and `## Out of scope` sections, cut to a share of 24,000 characters in all.

Three labels mark where an issue stands with discuss, and the skill that does it writes the label in the same step. GitHub creates a label that the repo lacks, in grey, on first use.

| Label | Means | Written by |
|---|---|---|
| `engineering:shaped` | discuss has finished the issue, so it is left to Build. | discuss, for the issue it writes, new or rewritten from a request; slice, for each sub-issue; anneal, for its umbrella issue and each fix sub-issue. |
| `engineering:umbrella` | The issue is an umbrella issue. It only helps a person browsing GitHub: no skill reads it. | discuss, for an umbrella issue; anneal, for its umbrella issue. |
| `engineering:needs-discussion` | A shaped issue was sent back to discuss, so it shows as a request with the fact `sent back`. | execute, after your yes to its question whether to send an affected issue back; discuss removes it when it rewrites the issue, and then adds `engineering:shaped`. |

An issue carries at most one of `engineering:shaped` and `engineering:needs-discussion`. An issue shaped before the label existed needs `engineering:shaped` by hand, or a new discuss run. The old labels `status:ready`, `status:in-progress`, `status:needs-review` and `umbrella` do nothing now: delete them by hand from the repo's Labels page, which also removes them from every issue.
