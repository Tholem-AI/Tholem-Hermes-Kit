# Tholem Hermes Kit

Tholem Hermes Kit is a safety-first runtime framework for Hermes-based project execution. Ported from the [Tholem Cursor Kit](https://github.com/Tholem-AI/Tholem-Cursor-Kit) with full feature parity adapted for the Hermes agent harness.

## What This Provides

The kit includes:

- `AGENTS.md` — always-on governance, execution lifecycle, safety, quality, and constraint policy
- `agents/` — role-specific agent contracts (SKILL.md files for research, planning, execution, review)
- `skills/` — guided workflows (bootstrap, orchestration, roadmap, documentation)
- `hooks/` — Hermes-equivalent automation patterns and examples
- `docs/` — user-facing documentation and guides

## Core Philosophy

- **Safety first**: changes should be review-gated and evidence-backed
- **Low-friction adoption**: copy kit surfaces and start immediately
- **Operational clarity**: role boundaries and artifacts stay explicit
- **Documentation continuity**: behavior changes should stay aligned with docs

## Quickstart

1. Follow [INSTALL.md](INSTALL.md) to install the kit. Three models are available:
   - **Model A (Per-Project):** Copy kit into project root, reference skills by path
   - **Model B (Global):** Register skills in `~/.hermes/config.yaml` (affects all sessions)
   - **Model C (Profile):** Use Hermes profiles for isolated environments
2. Optionally run bootstrap for requirements-driven initialization.
3. Use role-focused subagents and RIPER checkpoints for non-trivial work.

## Documentation Map

- [Installation Guide](INSTALL.md)
- [Contributing](CONTRIBUTING.md)
- [Docs Index](docs/README.md)
- [Using Subagents](docs/using-subagents.md)
- [Using Automation Effectively](docs/using-hooks.md)
- [RIPER + Subagents Workflow](docs/riper-with-subagents.md)
- [Bootstrap Flow Deep Dive](docs/bootstrap-flow.md)

## Original Cursor Kit

The upstream Cursor-native version is at [Tholem-AI/Tholem-Cursor-Kit](https://github.com/Tholem-AI/Tholem-Cursor-Kit). This Hermes port replicates all features with Hermes-specific adaptations:

- Cursor `.cursor/rules/*.mdc` -> `AGENTS.md` (system instructions)
- Cursor `.cursor/agents/*.md` -> `agents/*/SKILL.md` (Hermes skills)
- Cursor `.cursor/skills/*/SKILL.md` -> `skills/*/SKILL.md` (Hermes skills)
- Cursor hooks.json shell scripts -> `hooks/` with Hermes cron/background equivalents

## Testing-Phase Disclaimer

This framework intentionally changes default agent behavior through custom rules, agents, skills, and optional automation. Outputs can be unsuitable without review. You are responsible for validating generated changes before applying them in your project. See [LICENSE](LICENSE) for legal terms and limitations.
