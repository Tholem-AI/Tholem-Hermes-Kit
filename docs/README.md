# Documentation Index

This index maps the documentation for the Tholem Hermes Kit.

## Getting Started

- [README](../README.md) — Project overview and how the kit works
- [Installation Guide](../INSTALL.md) — Setup, scoping, and how Hermes loads files

## Core Guides

- [Using Subagents](using-subagents.md) — How agent SKILL.md files work and how to invoke them via `delegate_task`
- [Using Automation Effectively](using-hooks.md) — Hook scripts and their Hermes equivalents
- [RIPER + Subagents Workflow](riper-with-subagents.md) — Phase-driven orchestration with evidence-first handoffs
- [Bootstrap Flow Deep Dive](bootstrap-flow.md) — Requirements-driven setup and review gate expectations

## Governance and Reference

- [System Instructions](../AGENTS.md) — Always-on governance, safety, quality, and constraint policy
- [Contributing Guide](../CONTRIBUTING.md) — Maintainer expectations and documentation discipline
- [Hooks Reference](../hooks/README.md) — Shell scripts for automation patterns

## Lifecycle and Tracking
- [ROADMAP](../ROADMAP.md) — Canonical checkpoints for kit hygiene, reference classification, status progression, and self-reference (minimal condensed entry per roadmap-updater skill). Detailed plans/evidence in `~/.hermes/plans/` (2026-06-08_000000-solem-hermes-kit-hygiene-cleanup.md RIPER + 2026-06-08_194645-tholem-hermes-kit-execution-ready-plan.md with classification + handoff) + root cleanup plan. No duplicate tracking created in kit. This closes hygiene RIPER (doc-maintainer + roadmap-updater after review).
- Planning artifacts are superseded by ROADMAP.md (per documentation-maintainer doc lifecycle rules: planning -> condensed active reference).
- Staging gate: not triggered for this work (explicit user-requested hygiene; no candidate items from audit).

## How Things Work (Quick Reference)

| Question | Answer |
|----------|--------|
| Does AGENTS.md load automatically? | Yes, when Hermes CWD is the project root. Hermes does NOT walk parent directories for AGENTS.md. |
| Do agent skills trigger automatically? | No. They are SKILL.md files invoked via `delegate_task` calls. |
| Do workflow skills trigger automatically? | No. They are SKILL.md files invoked via `delegate_task` calls. |
| Do hook scripts trigger automatically? | No. They are shell scripts invoked via `terminal()`, `cronjob()`, or `execute_code()`. |
| How do I make skills discoverable? | Register `agents/` and `skills/` in `skills.external_dirs` (see INSTALL.md). |
| What is RIPER? | Research -> Plan -> Execute -> Review. A workflow pattern, not an automatic trigger. |
| Can I use this kit with multiple projects? | Yes, use Hermes profiles (Model C) for isolation. |

## Reference Organization (2026-06-08 hygiene)

General-purpose kit references were centralized to `skills/references/` (canonical location for shareable components).

Project-specific/narrow references remain in their original skill subdirectories (e.g. `skills/riper-orchestrator/references/`) and must not be moved without explicit classification and user approval.

See `ROADMAP.md` for the full general vs narrow lists and decision context.
