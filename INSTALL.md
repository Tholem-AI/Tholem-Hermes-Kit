# Installation Guide (2026)

This is the canonical setup and quickstart guide for the Tholem Hermes Kit.

## Quickstart (Fast Path)

1. Copy kit surfaces into your project root:
   - `AGENTS.md`
   - `agents/`
   - `skills/`
   - `hooks/`
   - `docs/`
2. Register skills for discovery:
   ```bash
   hermes config set skills.external_dirs '["$(pwd)/agents", "$(pwd)/skills"]'
   ```
3. Restart your Hermes session. Hermes loads `AGENTS.md` from the project root automatically; skills are indexed at session start.
4. Optionally run bootstrap for requirements-driven setup.

## Installation Models

The kit supports two installation models. Choose based on your needs:

### Model A: Per-Project (Recommended for most users)

Copy the kit into your project root. `AGENTS.md` is loaded automatically from CWD. Skills must be referenced by full path in `delegate_task` calls.

```bash
cp -r Tholem-Hermes-Kit/* /path/to/your/project/
```

Skills are not auto-indexed. Invoke them explicitly:

```python
delegate_task(
    goal="Use the research-agent skill. Full skill instructions:\n\n$(cat /path/to/your/project/agents/research-agent/SKILL.md)",
    context="...",
    toolsets=["terminal", "file", "search", "web"]
)
```

Or use the `riper-orchestrator` skill to manage phase delegation.

**Pros:** Scoped to one project, no global config changes.
**Cons:** Skills not in Hermes index; must reference by path or copy instructions into prompts.

### Model B: Global Registration (Recommended for multi-project use)

Register the kit skills with Hermes so they are discoverable in all sessions.

```bash
cp -r Tholem-Hermes-Kit/* /path/to/your/project/
cd /path/to/your/project
hermes config set skills.external_dirs '["$(pwd)/agents", "$(pwd)/skills"]'
```

Restart your Hermes session. Hermes loads `AGENTS.md` from the project root automatically; skills from `external_dirs` are indexed at session start.

**Important:** `skills.external_dirs` is set in `~/.hermes/config.yaml`, which is global. The kit skills will be available in every Hermes session on this machine, not just this project. If you have multiple projects, consider using Hermes profiles to isolate them.

**Pros:** Skills appear in `hermes skills list`, auto-discovered by the agent, full RIPER workflow support.
**Cons:** Global scope — affects all Hermes sessions on the machine.

### Model C: Profile-Scoped (Recommended for isolated environments)

Use Hermes profiles for per-environment isolation:

```bash
hermes profile create tholem --clone
hermes profile use tholem
hermes config set skills.external_dirs '["/path/to/your/project/agents", "/path/to/your/project/skills"]'
```

The profile isolates config, skills, and state. Switch back to default with `hermes profile use default`.

**Pros:** Fully isolated — kit skills only active in the profile.
**Cons:** Requires profile management.

## Tier B: Optional Bootstrap (Requirements-Driven)

Use Tier B when you want stack-aware placeholder population and initial planning docs.

1. Add project context artifacts if available (e.g., `requirements.md`, PRD files, ADRs, architecture notes, API specs, implementation constraints, or design docs).
2. Run the canonical bootstrap prompt:

> Bootstrap this project using the included bootstrap-project skill. Auto-discover relevant requirements and context docs in the repository, initialize or update ROADMAP.md, generate docs/File-Structure-Reference.md and docs/Project-Constraints.md, populate required placeholders, and present a reviewable plan/diff before final acceptance. If critical context is ambiguous or missing, ask me to attach the most relevant files (PRD, ADR, architecture notes, API specs, or constraints docs) before applying changes.

3. Review the proposed changes before applying anything.

## Mandatory Review Gate

Bootstrap must be review-gated:

- In Plan Mode, review and approve the build plan before implementation
- In Agent mode, review generated diffs/checkpoints and accept or request changes
- Never accept inferred values silently; confirm assumptions and unresolved conflicts first

## Inference Precedence

Bootstrap should infer stack/version constraints in this order:

1. Project requirements/design docs
2. Detected project configuration files
3. Conservative fallback defaults (explicitly labeled as assumptions)

## What This Guide Avoids

- No cleanup-heavy post-install steps
- No deletion-first workflow
- No requirement to manually remove bootstrap artifacts from runtime files
- No dependency on undocumented memory automation behavior; documentation continuity remains mandatory

## Notes on Validation

- Normal installation does not require migration-governance scripts
- Review generated changes before applying them, especially during bootstrap

## Next Documentation

- [Docs Index](docs/README.md)
- [Using Subagents](docs/using-subagents.md)
- [Using Automation Effectively](docs/using-hooks.md)
- [RIPER + Subagents Workflow](docs/riper-with-subagents.md)
- [Bootstrap Flow Deep Dive](docs/bootstrap-flow.md)
