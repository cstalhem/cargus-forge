---
adr: 007
title: Question, delete and simplify before speeding up or automating
status: active
---

# ADR-007: Question, delete and simplify before speeding up or automating

- **Decision:** The engineering plugin follows five principles, in this order, in its own design and in the process it runs. discuss applies them to every request in its challenge round, which opens with what is wrong today, what the user asked for and what stays the same, and never replaces what the user asked for without asking. In its design recommendations it applies delete and simplify to each part that keeps state, leads each recommendation with the cheapest option that could work and names the heavier design as its fallback, with its upkeep cost, and states a point with one sensible answer as a default instead of asking it. Before its first round it reads the official docs of any external tool the request touches and the open issues and PRs, and the challenge says whether the tool already does what the request asks and lists each overlapping issue and PR.
- **Source:** [#181](https://github.com/cstalhem/cargus-forge/issues/181), [#243](https://github.com/cstalhem/cargus-forge/issues/243), [#352](https://github.com/cstalhem/cargus-forge/issues/352), [#480](https://github.com/cstalhem/cargus-forge/issues/480)

## Details
- **The principles, in order:**
  1. Question every requirement. Each one has a source, and a requirement from a trusted source is questioned too.
  2. Delete any part or step you can. Some will come back later, and that is expected.
  3. Simplify and optimise what is left. Never simplify a part that should not exist.
  4. Speed up the cycle time, only after the first three.
  5. Automate last, once the first four leave nothing to cut.
- **The challenge round** is discuss's first round. It opens with two or three plain sentences: what is wrong today, what the user asked for and what stays the same. It lists the request and each of its requirements with a source and a verdict of keep, simplify or delete, and asks each simplify or delete verdict as a question with the reason for its recommendation. A verdict never replaces what the request asks for; if it would, it stays a question. A request to speed up or automate a step first gets the question whether that step, or the part that makes it needed, could be deleted or simplified.
- **A source, not a person:** a source is the user's words in the request, an issue, an ADR or the code. A requirement with no source gets the verdict delete.
- **Deletions are decisions:** removing a part that exists in the repo is a `D<n> · Delete: <part>` decision with its own scenario, so verify checks that the part is gone. A requirement cut from a request gets no decision; the original wording stays under the issue's `## Request`.
- **The human boundary:** when a request automates or delegates work, the challenge also asks where the human boundary lies: which steps the user keeps, and which must never wait for the user. Later rounds design for it.
- **Design recommendations get the same lens:** a part that keeps state gets one line (the state, where its truth lives, what happens when the two disagree), and a part that keeps a copy of a fact that a command can read gets simplify or delete, as the request's requirements do. Parts are added in design rounds, after the challenge has run, so the check runs there.
- **Smallest first:** each design recommendation leads with the cheapest option that could work, such as a one-line instruction, the framework's default or a deletion, and names the heavier design as the fallback, with its upkeep cost.
- **Defaults:** a point with one sensible answer is not a question. The round states it as one line, `Default: <answer>, because <why>`, before the numbered questions; "yes" accepts it, and the user can override it as they would a question.
- **Research before the first round:** discuss's Load step reads the official docs for the version in use of any external tool, framework or platform that the request touches, and lists the open issues and PRs that overlap it. Only discuss reads docs and the web; execute and verify build from the finished issue. Discuss checks each fact that a read-only command, a docs lookup or a throwaway test can settle, the request's own premise included, so a fact is asked as unchecked only when none of them can settle it. It stops each process and deletes each file that these checks left before the hand-off.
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
- **A fresh-context reviewer of discuss's draft ([#277](https://github.com/cstalhem/cargus-forge/issues/277)):** one more agent on every run; parked until plain rounds fail.
- **The principles in `references/rules.md`:** every skill injects it, and only discuss designs or asks.
- **The principles in the memory directory:** it is not in the repo, ships with no plugin and vanishes with a cloud container ([ADR-009](ADR-009-conventions-are-claude-code-rules.md)).

## Consequences
- Every discuss run has one more round. It is one line, `Challenge: nothing to cut`, when every verdict is keep.
- The challenge is checked by reading discuss's output, not by a test: the issue's verify command proves only that the text is there.
