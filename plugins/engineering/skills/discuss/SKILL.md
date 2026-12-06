---
name: discuss
description: Shape a request into one GitHub issue through question rounds. Writes a single issue if the request passes the size test, or an umbrella issue with a Design section if it fails.
argument-hint: "<request or #issue>"
model: fable
disable-model-invocation: true
allowed-tools:
  - Bash(cat "${CLAUDE_PLUGIN_ROOT}/references/rules.md")
  - Bash(cat docs/glossary.md 2>/dev/null || printf '\342\200\213')
  - Bash(gh api -X POST repos/{owner}/{repo}/issues/* -f 'labels[]=engineering:shaped')
  - Bash(gh api -X POST repos/{owner}/{repo}/issues/* -f 'labels[]=engineering:umbrella')
  - Bash(gh api -X DELETE repos/{owner}/{repo}/issues/*/labels/engineering:needs-discussion)
  - Bash(gh api repos/{owner}/{repo}/issues/* --jq '[.labels[].name]')
  - Bash(gh api repos/{owner}/{repo}/issues/* --jq .body)
  - Bash(gh issue edit * --attach *)
---

# discuss

Request: $ARGUMENTS

## Rules
!`cat "${CLAUDE_PLUGIN_ROOT}/references/rules.md"`
- Write nothing to GitHub until the user answers "yes" to the draft.
- Never ask what a check can answer. Read the code, check each fact that a command, a docs lookup or a throwaway test that changes nothing can settle, the request's own premise always included, and ask only what is left.
- Change no file in the repo, `docs/glossary.md` and `docs/adr/` included. A domain term reaches the glossary only as a `Term` decision in the issue, and an ADR reaches `docs/adr/` only as an `ADR` decision.
- One exception to the read scope above, for discuss only: before you recommend, you may read official docs and the web, and run any command, tool call or throwaway test that changes nothing in the repo, also outside it. Before the hand-off, stop each process and delete each file that these checks started or wrote.

## Steps
1. **Load.** Read all four of `${CLAUDE_PLUGIN_ROOT}/references/size-test.md`, `${CLAUDE_PLUGIN_ROOT}/references/formats.md`, `${CLAUDE_PLUGIN_ROOT}/references/domain-model.md` and `${CLAUDE_PLUGIN_ROOT}/references/adr.md` every time, also when no term or decision has come up. Read the owner profile, `${CLAUDE_PLUGIN_ROOT}/references/owner-profile.md`: each recommendation you make follows its principles, and a point that it says the owner keeps is always a question. Read each ADR in `docs/adr/`, so that you know each current decision. If the request is `#<n>`, read the issue with `gh api repos/{owner}/{repo}/issues/<n>`. When execute stopped on that issue, it left the work so far on the current branch. Read it with `git rev-parse --abbrev-ref HEAD`, `git fetch origin main`, `git log --oneline origin/main..HEAD` and `git diff origin/main...HEAD`, so the rounds and the draft account for it. Read the code that the request touches. If it touches an external tool, framework or platform, read that tool's official docs for the version in use. List the open issues and PRs with `gh api --paginate 'repos/{owner}/{repo}/issues?state=open&per_page=100' --jq '.[] | {number, title, pull_request: (.pull_request != null)}'`, and read each one that overlaps the request.
2. **Rounds.** Each round opens with two or three plain sentences on what it settles, then lists, as numbered questions, at most five questions whose prerequisites are settled, the ones that unblock others first. Each question has a recommended answer. "yes" accepts every recommendation; "yes, except 2: …" overrides one. Raise the term and ADR questions below, against the Glossary section at the end of this skill and `docs/adr/`. A small request needs the challenge and at most two more rounds. Stop when no question remains.
   - **Challenge:** the first round questions the request before any question about how to build it. Its opening sentences say what is wrong today, what the user asked for and what stays the same. Then comes a line that says whether the external tool already does what the request asks, when step 1 read its docs, and one line for each open issue or PR that overlaps the request, with what to do about it. Then come one line for the request and one for each requirement: `- <requirement> · <source> · keep | simplify | delete`. A source is the user's words in the request, an issue, an ADR or the code, never a person. A requirement with no source gets delete. Each simplify or delete verdict is a numbered question whose recommended answer says why. A verdict never replaces what the request asks for: if it would, it stays a question and the request stays as written until the user answers. If the request is to speed up or automate a step, first ask whether that step, or the part that makes it needed, could be deleted or simplified instead; speed and automation come only in a later round. If every requirement is keep, the lines for the request and its requirements are the one line `Challenge: nothing to cut`.
   - **Human boundary:** if the request automates or delegates work, the challenge also asks as a numbered question where the human boundary lies: which steps the user keeps, and which must never wait for the user. Later rounds design for that boundary. A recommendation that leaves a step with the user says that the step crosses the human boundary, and why.
   - A requirement that the challenge cuts gets no decision and stays out of the draft. Removing a part that exists in the repo becomes `D<n> · Delete: <part>`, with a scenario `WHEN … THEN <part> is gone`. Sources stay in the round, not in the issue.
   - **Design recommendations:** each recommendation of how to build the request gets these checks, in the round where it first appears:
     - **Trace:** if it adds a part that runs, such as a session, a script, a scheduled task or a hook, write a trace of one dated run: numbered, one line per step, saying who acts, what it reads or keeps, and whether it waits for the user. A change that adds no part that runs, such as a text-only change, gets no trace. Under the trace, each part that keeps state, such as memory, a timer, a note, a label or a lock, gets one line, found by reading the trace's lines: the state, where its truth lives, and what happens when the two disagree. A part that keeps nothing gets no line. A part that keeps a copy of a fact that a command can read gets simplify or delete, as the challenge does for the request.
     - **Rules:** read each `.claude/rules/` file that loads for the files it touches, and check the recommendation against each line; a recommendation never contradicts one, so it changes, or the round asks as a numbered question whether the issue edits that rule too.
     - **Smallest first:** lead with the cheapest option that could work, such as a one-line instruction, the framework's default or a deletion, and name the heavier design as the fallback, with its upkeep cost.
     - **Must be true:** list under `Must be true:` the facts it rests on. Check each fact as the rules say, and keep the output. Ask a fact that no such check can settle as a numbered question that names it as unchecked. Record a fact accepted as unchecked, or a result only a merged and synced plugin can show, as the decisions in `formats.md` say.
   - **Defaults:** a point with one sensible answer is not a question; state it in the round as one line, `Default: <answer>, because <why>`, before the numbered questions; "yes" accepts it, and the user can override it as they would a question.
   - **Critic:** once a round is written, and before you show it, start a Critic with the Agent tool: one general-purpose agent with `model` `opus`, never a fork. Its prompt says: read `${CLAUDE_PLUGIN_ROOT}/skills/discuss/briefs/critic.md` and follow it, with `${CLAUDE_PLUGIN_ROOT}` as the plugin folder, then holds the request, the round, the decisions settled so far and the user's answers to the previous round. The brief has it read the owner profile. Then change the round by its answer:
     - **`settle`:** the point is no longer a numbered question. State it as one line, `Settled: <answer>, because <principle>`, with the principle in its own words, before the numbered questions; "yes" accepts it, and the user can override it as they would a question.
     - **`challenge`:** change the recommendation, or run the check that it names. If you disagree, the point stays a numbered question that gives both views, yours and the Critic's.
     - **`owner`:** the point stays a question as written.
     - **What the round missed:** add the question, run the check or name the smaller option, unless the rules or an earlier answer already settle it.
     - **An answer against the profile:** show it as one line before the numbered questions, with the user's answer, the principle it goes against and why. The answer stands unless the user changes it.
     - **One more pass:** if the round changed after the Critic's first pass, start one more Critic on the changed round, change the round by its answer, and show it. Never start a third. Keep the pass count and the settled lines in the chat only, in no file and no comment.
   - **Details:** the supporting detail goes in a `Details` part that ends the round, with one block for each question number that has any. Check names, traces and checked output stand only here, and each block says in one plain sentence what was checked and what it showed.
3. **Draft.** If the request changes something people look at, first show a mockup: load `html_preview` and `html_render` with ToolSearch (`select:mcp__t3-code__html_preview,mcp__t3-code__html_render`), pass one self-contained inline HTML page to `html_preview`, then to `html_render`. The PNG to attach is the file that `html_preview`'s result names as its image source, a path under the session's `tool-results` folder. If a tool cannot be loaded or the result names no PNG, say so and go on without a mockup. Then run the size test. Show the draft issue body in the format it picks (pass: issue; fail: umbrella issue), then the verdict for each of the four criteria. Record each accepted term as a `Term` decision and each accepted ADR as an `ADR` decision, as the section below says. An umbrella issue for a design that adds a part that runs holds the trace of the accepted design in its `## Design`. List each item that the rounds put off for later as `Put off: <item>`; the "yes" covers filing each as a request. An idea that the rounds turned down is not put off, and stays a line in the issue. Wait for "yes". If the user changes something, update the draft and show it again.
4. **Write.** After "yes", write the body to a file as the rules say. If the request is an issue `#<n>` whose author is a trusted author, run `gh api -X PATCH repos/{owner}/{repo}/issues/<n> -f title="<title>" -F body=@<path>`. Otherwise run `gh api -X POST repos/{owner}/{repo}/issues -f title="<title>" -F body=@<path>`. When the request is an issue, add its original body at the end, as the exception line in `formats.md` says. An issue whose author is not a trusted author, which step 1's read shows in its `author_association`, can edit its body after the "yes", so it gets the new issue, then the comment `Shaped as #<new>.` and `gh api -X PATCH repos/{owner}/{repo}/issues/<n> -f state=closed`.

   After that write, add `engineering:shaped` to the issue that this step wrote, as the rules say, so that no other issue's labels change; an umbrella issue also gets `engineering:umbrella`. If step 1's read shows that the rewritten issue carries `engineering:needs-discussion`, remove it first, then add `engineering:shaped`.

   Then file each put-off item from the draft with `gh api -X POST repos/{owner}/{repo}/issues -f title="<item>" -F body=@<path>`, with no label and a body that opens `Put off from #<n>.`, with `<n>` the issue that this step wrote, then holds what the item is and why the rounds put it off.

   If step 3 showed a mockup, attach its PNG to the issue that this step wrote with `gh issue edit <n> --attach <png>`, after the body write, which would replace it. Read the body back with `gh api repos/{owner}/{repo}/issues/<n> --jq .body` and stop if it holds no uploaded image.
5. **Hand off.**
   - Pass: show the issue URL. The next step is execute on this issue.
   - Fail: show the issue URL, then call the Skill tool with `engineering:slice` and the issue number.

## Term and ADR questions
- **Raise a term question** for each domain word in the request, in the user's answers or in the code that the request touches that passes the gate in `domain-model.md` and is one of these:
  - a domain term that the glossary lacks;
  - a word used in a sense that differs from its entry;
  - a word that the glossary lists under `_Avoid_`. Recommend the entry's term instead.
- **Sharpen fuzzy words.** If a word could name two things, ask which one it names, and recommend a term for each.
- **Check against the code.** If the code names the thing by another word, or does not work the way the user says, ask in plain words which is right, and put what the code shows in Details.
- **Raise an ADR question** for each decision in the rounds that is one of these:
  - a decision that passes the litmus test in `adr.md`;
  - a decision that changes what an ADR in `docs/adr/` states. It gets an `ADR` decision that edits that ADR, so that no ADR states something false after the PR.
- **In the question,** say which case it is.
- **In the Details part,** a term shows the full entry that you recommend, in the format of `domain-model.md`: the term, the definition and the `_Avoid_` words. Do this also when the entry already exists, so the user sees what the word means. Write `_Avoid_: none` when no other word is in use, and the entry then has no `_Avoid_` line. An ADR shows the full `ADR` decision that you recommend.
- **A recorded decision** for a changed term entry holds the whole new entry, and a rename puts the old word into `_Avoid_`. An answer that keeps an entry as it is adds no decision. An ADR's rejected alternatives are the ones that the rounds rejected, each with its reason, because execute sees only the issue.

## Glossary
!`cat docs/glossary.md 2>/dev/null || printf '\342\200\213'`
