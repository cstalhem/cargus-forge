# Architecture decision records

Each ADR states one current decision. ADRs are living documents, and git holds their history.

| ADR | Title | Status | Notes |
|---|---|---|---|
| [ADR-001](ADR-001-github-is-the-work-state-store.md) | GitHub is the only store of work state | active | |
| [ADR-002](ADR-002-feature-branch-per-umbrella.md) | One feature branch for each umbrella issue | active | builds on ADR-001 |
| [ADR-004](ADR-004-skills-load-on-demand-scripts-fetch-facts.md) | Skills load on demand, and scripts fetch the facts | active | |
| [ADR-005](ADR-005-engineering-replaces-older-plugins.md) | Engineering replaces knowledge-system and adr-management | active | |
| [ADR-006](ADR-006-engineering-runs-in-paseo-agents.md) | Engineering runs in Paseo agents on one host | active | builds on ADR-001, ADR-002 |
| [ADR-007](ADR-007-question-delete-simplify-first.md) | Question, delete and simplify before speeding up or automating | active | |
| [ADR-008](ADR-008-autopilot-builds-ready-issues-unattended.md) | Autopilot builds ready issues in a run you start | active | builds on ADR-001, ADR-004, ADR-006 |
| [ADR-009](ADR-009-conventions-are-claude-code-rules.md) | Conventions are Claude Code rules in the repo | active | |
| [ADR-010](ADR-010-anneal-shapes-fixes-without-discuss.md) | An anneal shapes behaviour-preserving fixes without discuss | active | builds on ADR-008 |
| [ADR-011](ADR-011-build-acts-only-on-trusted-authors.md) | Build acts only on items by trusted authors | active | builds on ADR-001 |
| [ADR-012](ADR-012-code-carries-no-comments.md) | Code carries no comments, and a ratchet holds the count | active | builds on ADR-009 |
| [ADR-013](ADR-013-setup-writes-a-setup-umbrella.md) | Setup analyses the repo and writes a ready umbrella issue | active | |
