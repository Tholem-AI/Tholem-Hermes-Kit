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
