---
adr: 007
title: Question, delete and simplify before speeding up or automating
status: active
---

# ADR-007: Question, delete and simplify before speeding up or automating

- **Decision:** The engineering plugin follows five principles, in this order, in its own design and in the process it runs. discuss applies them to every request in its challenge round, which opens with what is wrong today, what the user asked for and what stays the same, and never replaces what the user asked for without asking. In its design recommendations it applies delete and simplify to each part that keeps state, leads each recommendation with the cheapest option that could work and names the heavier design as its fallback, with its upkeep cost, and states a point with one sensible answer as a default instead of asking it. Before its first round it reads the official docs of any external tool the request touches and the open issues and PRs, and the challenge says whether the tool already does what the request asks and lists each overlapping issue and PR. Before discuss shows a round, a Critic, a fresh Paseo agent on Codex's GPT-6.3-Astra that gets the request, the round, the decisions so far and the owner profile, settles each point the profile decides, challenges each recommendation the profile contradicts and leaves taste, intent, scope and outside facts to the user; discuss shows each settled point as one line that the user can override, after at most two passes. Removing a part that exists in the repo is a `D<n> · Delete: <part>` decision with no scenario of its own, and execute removes the part with its tests.
- **Source:** [#181](https://github.com/cstalhem/cargus-forge/issues/181), [#243](https://github.com/cstalhem/cargus-forge/issues/243), [#352](https://github.com/cstalhem/cargus-forge/issues/352), [#480](https://github.com/cstalhem/cargus-forge/issues/480), [#512](https://github.com/cstalhem/cargus-forge/issues/512), [#514](https://github.com/cstalhem/cargus-forge/issues/514)

## Details
- **The principles, in order:**
  1. Question every requirement. Each one has a source, and a requirement from a trusted source is questioned too.
  2. Delete any part or step you can. Some will come back later, and that is expected.
  3. Simplify and optimise what is left. Never simplify a part that should not exist.
  4. Speed up the cycle time, only after the first three.
  5. Automate last, once the first four leave nothing to cut.
- **The challenge round** is discuss's first round. It opens with two or three plain sentences: what is wrong today, what the user asked for and what stays the same. It lists the request and each of its requirements with a source and a verdict of keep, simplify or delete, and asks each simplify or delete verdict as a question with the reason for its recommendation. A verdict never replaces what the request asks for; if it would, it stays a question. A request to speed up or automate a step first gets the question whether that step, or the part that makes it needed, could be deleted or simplified.
- **A source, not a person:** a source is the user's words in the request, an issue, an ADR or the code. A requirement with no source gets the verdict delete.
- **Deletions are decisions:** removing a part that exists in the repo is a `D<n> · Delete: <part>` decision with no scenario of its own. execute removes the part with its tests, and verify's Test integrity row does not count a removed test of that part as a fake-green move. verify's verdict is FAIL when the issue's Verify command or a pre-PR check fails, so a removal that breaks the repo does not pass. A requirement cut from a request gets no decision; the original wording stays under the issue's `## Request`.
- **The human boundary:** when a request automates or delegates work, the challenge also asks where the human boundary lies: which steps the user keeps, and which must never wait for the user. Later rounds design for it.
- **Design recommendations get the same lens:** a part that keeps state gets one line (the state, where its truth lives, what happens when the two disagree), and a part that keeps a copy of a fact that a command can read gets simplify or delete, as the request's requirements do. Parts are added in design rounds, after the challenge has run, so the check runs there.
- **Smallest first:** each design recommendation leads with the cheapest option that could work, such as a one-line instruction, the framework's default or a deletion, and names the heavier design as the fallback, with its upkeep cost.
- **Defaults:** a point with one sensible answer is not a question. The round states it as one line, `Default: <answer>, because <why>`, before the numbered questions; "yes" accepts it, and the user can override it as they would a question.
- **Research before the first round:** discuss's Load step reads the official docs for the version in use of any external tool, framework or platform that the request touches, and lists the open issues and PRs that overlap it. Only discuss reads docs and the web; execute and verify build from the finished issue. Discuss checks each fact that a read-only command, a docs lookup or a throwaway test can settle, the request's own premise included, so a fact is asked as unchecked only when none of them can settle it. It stops each process and deletes each file that these checks left before the hand-off.
- **The owner profile** is `references/owner-profile.md` in the plugin: twelve numbered principles for how the owner decides, and the line on what the owner always keeps. discuss reads it when it loads, and its recommendations follow it. It changes only through an issue and a PR.
- **The Critic** is one Paseo agent on Codex's GPT-6.3-Astra, a model from another maker than the one that wrote the round, that discuss starts on each round before it shows it. discuss ends its turn, Paseo wakes it when the Critic has answered, and discuss archives the Critic once it has read the answer. discuss answers the Critic's permission requests itself, and allows only one that reads. A round whose Critic gives no usable answer, one verdict for each question, is shown as it stands, with a line that says so. Its task is in `skills/discuss/briefs/critic.md`. It may read the repo and run any check that changes nothing, and it writes nothing to the repo or to GitHub.
- **One verdict for each question:** `settle: <answer>` or `challenge: <what is wrong>`, each with the principle's number, or `owner: <why>`. Then the Critic lists what the round missed, and each answer of the user to the previous round that goes against the profile, which the next round shows.
- **What discuss does with a verdict:** a settled point becomes one line, `Settled: <answer>, because <principle>`, before the numbered questions; "yes" accepts it, and the user can override it as they would a question. A challenge changes the recommendation or runs the missing check, and when discuss disagrees the point stays a question that gives both views. A point that is taste (looks, names, wording), what the user wants, how big the scope is, a fact from outside the repo or the yes to the draft is the owner's, and stays a question.
- **At most two passes:** a round that changed after the Critic's first pass gets one more Critic, and never a third. The pass count and the settled lines are kept nowhere but the chat.
- **Only discuss challenges.** slice, execute and verify take the shaped issue as it is.
- **The plugin applies them to itself:** #181 runs the plugin's own skills through the challenge.

## Rejected alternatives
- **Name the person behind each requirement:** in a repo with one maintainer the person is nearly always the user, so it rules out little. A source can be checked.
- **A challenge in every phase:** more process, which is what the principles cut.
- **Sources in the issue body:** longer issues for no change in what gets built. The decisions already record what the challenge settled.
- **Skip the challenge for small requests:** discuss would then decide what counts as small, and requirements slip through there.
- **Track the rule that at least 10% of deletions come back:** discuss has nothing to measure it against, and git keeps what was deleted.
- **A state check in the challenge round only:** parts that keep a copy of a fact are added in later design rounds, after the challenge has run.
- **A review pass over the finished draft:** a copy found after the user has accepted the design costs a reversal.
- **A state line for every moving part:** most parts keep no state, and their lines bury the ones that do.
- **A separate research phase ([#200](https://github.com/cstalhem/cargus-forge/issues/200)):** a second phase for reading that discuss's Load step already does.
- **Check facts only after designing:** in 8 sessions the research that the user forced changed the design, so a design made before the check is made twice.
- **A needs check on each part a recommendation adds:** 24 incidents of more machinery than needed happened with it in place, because it asks for a reason to add a part and not for the cheapest option first.
- **A fresh reviewer once, on the finished draft ([#277](https://github.com/cstalhem/cargus-forge/issues/277)):** a flaw found after the user accepted the design costs a reversal, and the Critic reads each round instead.
- **A typed skill that runs discuss as a child:** a second skill, a child thread and a report format to keep up, for the same back-and-forth.
- **A stand-in that answers every question:** since #498 nearly all answers that were not a plain yes were taste, intent or outside facts.
- **Settled points hidden from the user:** 2 of 12 settled answers in a replay of six past rounds were wrong.
- **The profile in the user's home folder:** no history and no review of a change.
- **A profile that updates itself from chats:** a second part that runs, with no shown need.
- **The principles in `references/rules.md`:** every skill injects it, and only discuss designs or asks.
- **The principles in the memory directory:** it is not in the repo, ships with no plugin and vanishes with a cloud container ([ADR-009](ADR-009-conventions-are-claude-code-rules.md)).
- **A scenario that says the part is gone:** no no-test reason fits it when the part is code, so verify failed a finished PR (cstalhem/paseo-plugins#46).
- **A verify row for each Delete decision, with a Delete decision section in `formats.md`:** a sixth kind of row and a format to keep up, for a check that no failed verify report in this repo was about.
- **A rule that every issue with a Delete decision searches for the part in its Verify command:** discuss already adds such a search in about half of the past issues with a removal, where the part has a name a search can find.
- **A fifth no-test reason for a removal that the Verify command's search proves:** it lets the Verify command stand in for a scenario test, which the four no-test reasons exist to stop.

## Consequences
- Every discuss run has one more round. It is one line, `Challenge: nothing to cut`, when every verdict is keep.
- Every round costs one Critic agent on Codex before the user sees it, and two when the first pass changed the round. discuss ends its turn for each, so a round reaches the user a few turns after it is written, and the turn that applies the Critic's answer runs on the session's model.
- discuss gets a Critic only in a Paseo agent on a host where the Codex provider is available.
- A settled line can be wrong, so the user reads each one; the replay behind the Critic used rounds the profile was written from, so how well it sorts a new round is unchecked.
- The challenge is checked by reading discuss's output, not by a test: the issue's verify command proves only that the text is there.
