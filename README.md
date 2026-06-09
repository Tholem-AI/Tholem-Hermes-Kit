# Tholem Hermes Kit

A safety-first runtime framework for Hermes-based project execution. Ported from the [Tholem Cursor Kit](https://github.com/Tholem-AI/Tholem-Cursor-Kit) with full feature parity adapted for the Hermes agent harness.

## What This Provides

| Component | Files | Purpose |
|-----------|-------|---------|
| Governance | `AGENTS.md` | Always-on rules for safety, quality, execution lifecycle |
| Agents | `agents/` | 4 role-specific SKILL.md files (research, plan, execute, review) |
| Skills | `skills/` | 4 workflow SKILL.md files + `skills/references/` (canonical home for general-purpose reusable references; project-specific/narrow references remain in their original `skills/*/references/` subdirectories per guardrails — see ROADMAP.md for full classification) |
| Hooks | `hooks/scripts/` | Shell scripts for automation patterns |
| Docs | `docs/` | User-facing guides and reference |

## How It Works

The kit has three layers of operation:

1. **AGENTS.md** — Governance rules that Hermes loads automatically from the project root (CWD). These are always-on behavioral constraints covering safety, quality gates, and execution lifecycle policy.

2. **Agent Skills** — SKILL.md files in `agents/` that define role contracts (research, planning, execution, review). These do NOT auto-trigger. They are invoked via `delegate_task` calls by the main agent or orchestrator skills.

3. **Workflow Skills** — SKILL.md files in `skills/` that implement guided workflows (bootstrap, RIPER orchestration, roadmap updates, documentation maintenance). These do NOT auto-trigger. They are invoked by user prompts or by agent skills.

4. **Hook Scripts** — Shell scripts in `hooks/scripts/` for automation patterns (test loops, safety checks, formatting, health monitoring). These do NOT auto-trigger. They are manually invoked via `terminal()`, `cronjob()`, or `execute_code()`.

**Nothing triggers automatically except AGENTS.md.** Agent skills, workflow skills, and hook scripts must all be explicitly invoked.

## Quickstart

1. Install the kit — see [INSTALL.md](INSTALL.md) for three installation models:
   - **Model A (Per-Project):** Copy kit into project root, reference skills by path
   - **Model B (Global):** Register skills in `~/.hermes/config.yaml` (affects all sessions)
   - **Model C (Profile):** Use Hermes profiles for isolated environments

2. Ensure Hermes runs with the project root as CWD (required for AGENTS.md to load):
   ```bash
   hermes config set terminal.cwd '/path/to/your/project'
   ```

3. Optionally run bootstrap for requirements-driven initialization.

4. Use agent skills via `delegate_task` for role-focused work.

## Documentation

- [Installation Guide](INSTALL.md) — Setup, scoping, and how Hermes loads files
- [Using Subagents](docs/using-subagents.md) — How agent SKILL.md files work
- [Using Automation](docs/using-hooks.md) — Hook scripts and Hermes equivalents
- [RIPER Workflow](docs/riper-with-subagents.md) — Phase-driven orchestration
- [Bootstrap Flow](docs/bootstrap-flow.md) — Requirements-driven setup
- [ROADMAP](ROADMAP.md) — Kit lifecycle checkpoints, hygiene status, and self-reference (condensed; see also `~/.hermes/plans/` for detailed 2026-06-08 hygiene execution evidence + classification)
- [Contributing](CONTRIBUTING.md) — Maintainer expectations

## Original Cursor Kit

The upstream Cursor-native version is at [Tholem-AI/Tholem-Cursor-Kit](https://github.com/Tholem-AI/Tholem-Cursor-Kit). This Hermes port replicates all features with Hermes-specific adaptations:

- Cursor `.cursor/rules/*.mdc` -> `AGENTS.md` (system instructions)
- Cursor `.cursor/agents/*.md` -> `agents/*/SKILL.md` (Hermes skills)
- Cursor `.cursor/skills/*/SKILL.md` -> `skills/*/SKILL.md` (Hermes skills)
- Cursor `hooks.json` shell scripts -> `hooks/scripts/` with Hermes `cronjob`/`terminal()` equivalents

## Testing-Phase Disclaimer

This framework intentionally changes default agent behavior through custom rules, agents, skills, and optional automation. Outputs can be unsuitable without review. You are responsible for validating generated changes before applying them in your project. See [LICENSE](LICENSE) for legal terms and limitations.