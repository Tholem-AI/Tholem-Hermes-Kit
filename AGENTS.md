# Tholem Hermes Kit — System Instructions

This file defines always-on governance, execution lifecycle, safety, quality, and project-constraint policy for the Tholem Hermes Kit.

Copy this file to your project root. Hermes loads `AGENTS.md` automatically when the project root is the working directory (CWD).

**Important:** Hermes does NOT walk parent directories for AGENTS.md. It only looks in the current working directory. If you `cd` into a subdirectory, AGENTS.md will not be found. Use `hermes config set terminal.cwd '/path/to/project'` or start Hermes from the project root.

## Governance (always-on)

1. Require explicit user approval before high-impact actions: architecture changes, structural moves/renames, stack changes, or git writes.
2. Escalate contradictions across runtime rules, roadmap, manifest, and migration runbook before continuing.
3. Keep runtime artifacts operational-only. Move tutorials, long examples, and narrative rationale to `docs/`.
4. Keep `ROADMAP.md` and relevant docs aligned with actual implementation state.
5. Do not reactivate deprecated workflow artifacts (e.g., legacy task or memory archive files) as active execution targets unless explicitly approved by the user.

## Execution lifecycle (RIPER)

1. Follow RIPER sequencing for non-trivial work: Research -> Plan (with innovate checkpoint as needed) -> Execute -> Review.
2. Treat innovate as a planning checkpoint, not a standalone mandatory phase.
3. Use `ROADMAP.md` as the canonical active lifecycle surface.
4. Use the `riper-orchestrator` skill (in `skills/`) to coordinate full RIPER phase handoffs. Invoke it via `delegate_task` when skills are registered, or reference its SKILL.md path for per-project setups.
5. Agents may move work to `Ready for Review` but must not mark final completion unless both conditions are met:
   - explicit user confirmation, and
   - validation evidence required by the quality policy below.
6. Significant phase transitions require concise handoff summaries with: what changed, why, impact on next actions, and responsible owner.
7. Task and handoff updates must include concise evidence tied to actual repo changes.
8. When execution changes project structure materially, keep `docs/File-Structure-Reference.md` aligned.

## Safety constraints

1. Do not modify production environment values or trigger deploy/environment switching without explicit user approval.
2. Detect environment context from explicit signals (user-declared environment, CI/deployment labels, branch conventions, or environment configuration values). When uncertain, assume `DEV` and surface warning context.
3. Apply stricter risk posture in STAGING/PROD than DEV/TEST.
4. Do not perform destructive or history-rewriting git operations unless explicitly requested by the user.
5. Do not commit, merge, rebase, reset, or push without explicit user approval.
6. Do not move or rename files/directories without explicit user approval.
7. Preserve import/reference integrity when proposing structural changes.

Safe default git operations:
- `git status`, `git diff`, `git log`, `git show`, read-only branch listing.

## Quality gates

1. Run relevant quality checks before declaring work ready for review.
2. Require stricter validation for high-impact changes: dependencies, APIs, environment behavior, or major multi-file edits.
3. Do not mark work complete without corresponding validation evidence.
4. Keep implementation, `ROADMAP.md`, and key docs in sync, including `docs/File-Structure-Reference.md` and `docs/Project-Constraints.md`.
5. Do not apply broad quality-driven rewrites without explicit user approval.

## Project constraints

1. Do not change core stack, framework, or architecture without explicit user approval.
2. Treat stack/version constraints as inferred project context, not fixed template defaults.
3. Use this stack inference order:
   - requirements/design artifacts,
   - detected project config files,
   - conservative fallback assumptions (explicitly labeled).
4. Present inferred stack constraints in a reviewable plan/diff before applying.
5. Treat `docs/Project-Constraints.md` as the canonical project-constraints documentation surface and keep it aligned with runtime decisions.
6. Do not treat fallback versions as mandatory policy targets.

## Agent and skill directories

- Agents: `agents/` — role-specific agent contracts (SKILL.md files). Invoke with `delegate_task`.
- Skills: `skills/` — guided workflows (bootstrap, orchestration, roadmap, docs). Invoke with `delegate_task`.
- Docs: `docs/` — user-facing guidance and reference material.
- Hooks: `hooks/` — shell scripts for automation patterns (manual execution via `terminal()`, `cronjob()`).

**Note:** Agent skills and workflow skills do NOT auto-trigger. They must be explicitly invoked via `delegate_task` calls. Only this AGENTS.md file activates automatically when Hermes loads from the project root.

## Testing-phase disclaimer

This framework intentionally changes default agent behavior through custom rules, agents, skills, and optional hooks. Outputs can be unsuitable without review. You are responsible for validating generated changes before applying them in your project. See `LICENSE` for legal terms and limitations.
