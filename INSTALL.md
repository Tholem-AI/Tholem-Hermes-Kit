# Installation Guide

This is the canonical setup and quickstart guide for the Tholem Hermes Kit.

---

## How Hermes Loads Project Context (Verified)

Before installing, understand how Hermes discovers and loads project files. This matters for where you place files and how they activate.

### Context files (AGENTS.md, .hermes.md, CLAUDE.md, .cursorrules)

Hermes loads **one** project context file per session, in this priority order:

| Priority | File | Discovery |
|----------|------|-----------|
| 1 (highest) | `.hermes.md` / `HERMES.md` | Walks from CWD up to git root |
| 2 | `AGENTS.md` / `agents.md` | **CWD only** — no parent walk |
| 3 | `CLAUDE.md` / `claude.md` | **CWD only** — no parent walk |
| 4 (lowest) | `.cursorrules` / `.cursor/rules/*.mdc` | **CWD only** — no parent walk |

Only **one** of these loads per session (first match wins). `SOUL.md` from `~/.hermes/` loads independently of the above. Each file is capped at 20,000 characters.

**Critical: AGENTS.md is CWD-only.** Hermes does NOT walk parent directories for AGENTS.md. If you `cd` into a subdirectory, AGENTS.md in the project root will NOT be found. You must run Hermes with the project root as your working directory.

Set the working directory in Hermes config:
```bash
hermes config set terminal.cwd '/path/to/your/project'
```

Or start Hermes from the project root:
```bash
cd /path/to/your/project && hermes
```

### Skills

Skills are SKILL.md files discovered from two locations:

| Source | Scope |
|--------|-------|
| `~/.hermes/skills/` | Always scanned (global) |
| `skills.external_dirs` in `~/.hermes/config.yaml` | Global — affects ALL sessions |

There is no per-project skill discovery. Skills are either in `~/.hermes/skills/` or registered globally via `skills.external_dirs`.

**Important:** Agent skills (research-agent, planner-agent, executor-agent, reviewer-agent) are SKILL.md files. They do NOT auto-trigger. They must be explicitly invoked via `delegate_task` calls or by orchestrator skills.

### Hooks

Cursor's shell hooks (`hooks.json`) do not exist in Hermes. The kit provides shell scripts in `hooks/scripts/` that you invoke manually via `terminal()`, `cronjob()`, or `execute_code()`. There is no automatic hook triggering.

---

## Installation Models

Choose based on your needs. All models require AGENTS.md in the project root.

### Model A: Per-Project (Copy kit, reference skills by path)

Copy the kit into your project root. AGENTS.md loads automatically from CWD. Skills are not auto-indexed — invoke them by referencing their SKILL.md path in delegate_task calls.

```bash
cp -r Tholem-Hermes-Kit/* /path/to/your/project/
```

**When to use:** Single project, no desire to modify global config.

**What happens:**
- AGENTS.md loads automatically (CWD must be project root — see above)
- Agent skills require explicit path reference in prompts:
  ```
  delegate_task(
      goal="Follow these agent instructions:\n\n$(cat /path/to/your/project/agents/research-agent/SKILL.md)",
      context="...",
      toolsets=["terminal", "file", "search", "web"]
  )
  ```
- Workflow skills (riper-orchestrator, bootstrap-project, etc.) require explicit path reference
- Hook scripts in `hooks/scripts/` are available for manual execution

**Pros:** Scoped to one project, no global config changes.
**Cons:** Skills not in Hermes index; must reference by path or copy instructions into prompts.

### Model B: Global Registration (Register skills system-wide)

Copy the kit into your project root AND register skills in your global Hermes config.

```bash
# Run these from your shell (not inside a Hermes session)
cp -r Tholem-Hermes-Kit/* /path/to/your/project/
cd /path/to/your/project
hermes config set skills.external_dirs '["$(pwd)/agents", "$(pwd)/skills"]'
```

Skills are picked up automatically on the next agent turn — no session restart needed (skills are cached on config.yaml mtime and re-scanned each turn).

**Note:** `hermes config set` is a shell command, not a Hermes in-session command. Run it from your terminal before or between Hermes sessions.

**Important:** `skills.external_dirs` is set in `~/.hermes/config.yaml`, which is global. The kit skills will be available in every Hermes session on this machine, not just this project. If you have multiple projects with different kit versions, use Hermes profiles (Model C) instead.

**What happens:**
- AGENTS.md loads automatically from CWD (must still be project root — global skill registration does NOT change this)
- Skills are auto-discovered by Hermes
- `delegate_task` can reference skills by name: `goal="Use the research-agent skill..."`
- The agent's built-in skill matching can route to skills based on task description

**Pros:** Skills appear in `hermes skills list`, auto-discovered by the agent, full RIPER workflow support.
**Cons:** Global scope — affects all Hermes sessions on the machine.

### Model C: Profile-Scoped (Isolated environment)

Use Hermes profiles to isolate config, skills, and state per project.

```bash
# Run these from your shell (not inside a Hermes session)
hermes profile create tholem --clone
hermes profile use tholem
hermes config set skills.external_dirs '["/path/to/your/project/agents", "/path/to/your/project/skills"]'
```

The profile isolates config, skills, and state. Switch back to default with `hermes profile use default`.

**Note:** `hermes config set` is a shell command, not a Hermes in-session command.

**Pros:** Fully isolated — kit skills only active in the profile.
**Cons:** Requires profile management.

---

## Required: Set Your Working Directory

Regardless of installation model, AGENTS.md only loads from CWD. Ensure Hermes runs with the project root as the working directory.

**Option 1: Config-based (recommended)**
```bash
hermes config set terminal.cwd '/path/to/your/project'
```

**Option 2: Start from project root**
```bash
cd /path/to/your/project && hermes
```

**Option 3: Use the `-w` flag**
```bash
hermes -w /path/to/your/project
```

## Session Lifecycle (What Requires a Restart?)

| Action | When | Restart needed? |
|--------|------|-----------------|
| Set `terminal.cwd` | Before starting session | Yes — AGENTS.md is loaded once per session |
| Change `skills.external_dirs` | Anytime | No — skills are re-scanned each turn, cached on config.yaml mtime |
| Add/remove skills from external dirs | Anytime | No — picked up on next agent turn |
| Modify AGENTS.md | Anytime | Yes — AGENTS.md is loaded once at session start |
| Add `.hermes.md` to project root | Anytime | Yes — context files are loaded once at session start |
| Start a new chat (`/new`) | During session | Yes — a fresh session reloads all context files |

---

## Optional Bootstrap (Requirements-Driven Setup)

After installing, you can run the bootstrap-project skill to initialize project documentation:

```
Bootstrap this project using the included bootstrap-project skill. Auto-discover relevant requirements and context docs in the repository, initialize or update ROADMAP.md, generate docs/File-Structure-Reference.md and docs/Project-Constraints.md, populate required placeholders, and present a reviewable plan/diff before final acceptance.
```

For details, see [Bootstrap Flow Deep Dive](docs/bootstrap-flow.md).

---

## What Gets Installed

| File/Directory | Purpose | How It Activates |
|----------------|---------|------------------|
| `AGENTS.md` | Governance, safety, quality, execution policy | Auto-loaded by Hermes from CWD |
| `agents/` | Role-specific agent SKILL.md files | Explicit `delegate_task` or orchestrator |
| `skills/` | Workflow SKILL.md files (bootstrap, RIPER, roadmap, docs) | Explicit `delegate_task` or orchestrator |
| `hooks/scripts/` | Shell scripts for automation patterns | Manual execution via `terminal()`, `cronjob()` |
| `docs/` | Documentation and guides | Reference material |

---

## Next Documentation

- [Using Subagents](docs/using-subagents.md) — How agent skills work and how to invoke them
- [Using Automation Effectively](docs/using-hooks.md) — Hook scripts and Hermes equivalents
- [RIPER + Subagents Workflow](docs/riper-with-subagents.md) — Phase-driven orchestration
- [Bootstrap Flow Deep Dive](docs/bootstrap-flow.md) — Requirements-driven setup
