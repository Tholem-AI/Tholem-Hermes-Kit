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
4. Use the `riper-orchestrator` skill to coordinate full RIPER phase handoffs.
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

## Kit skills

The kit provides the following skills. They do NOT auto-trigger — invoke them by name in a prompt, via `delegate_task`, or through orchestrator guidance. How they become discoverable (global registration vs. per-project path reference) depends on your installation setup; see INSTALL.md.

### Agent skills (role contracts)

- `research-agent` — Read-only discovery and evidence capture. Use when you need scoped technical investigation before planning or execution.
- `planner-agent` — Execution-ready plan with innovate checkpoint. Use after research produces evidence-backed findings.
- `executor-agent` — Implementation slices with validator-gated progression. Use when executing approved plan slices.
- `reviewer-agent` — Final quality, risk, and release-readiness review. Use after execution before declaring work complete.

### Workflow skills (guided processes)

- `riper-orchestrator` — Coordinates full RIPER phase flow across agents with evidence-first handoffs. Use for non-trivial changes that benefit from structured phase delegation.
- `bootstrap-project` — Initializes a project from requirements and design artifacts. Use for initial setup or major re-initialization.
- `roadmap-updater` — Maintains `ROADMAP.md` checkpoints and status progression. Use when translating approved work into roadmap entries.
- `documentation-maintainer` — Keeps runtime documentation aligned with implemented behavior. Use when docs drift or policy changes are detected.

### Project structure reference

- `agents/` — Role-specific agent SKILL.md files
- `skills/` — Guided workflow SKILL.md files
- `docs/` — User-facing guidance and reference material
- `hooks/` — Shell scripts for automation patterns (invoked via `terminal()`, `cronjob()`, or `execute_code()`)

## File Search Protocol

To prevent errors, truncation, repeated failures, and token-wasting tool loops when using `search_files`:

- The `pattern` parameter is passed as a **regex** to ripgrep. Escape special characters for literal matches (e.g. `golem\.html`, `AGENTS\.md`, `\.py`).
- Always supply `file_glob` (e.g. `"*.py"`, `"*.md"`, `"*.html"`) to scope the search.
- Narrow with `path` (subdirectory preferred over root) rather than broad searches.
- Prefer `target="files"` or `output_mode="files_only"` for file discovery. Use content search only when matches + context are required.
- Set a low `limit` (20–50) to avoid noise and truncation.
- Explicitly avoid `.hermes/`, `.git/`, caches, `node_modules`, and large generated files by narrowing `path`.
- If `search_files` returns zero results, errors, or requires more than two calls on the same task, **immediately switch** to the terminal fallback:
  `terminal("rg --glob '!.hermes/**' --glob '!.git/**' 'pattern' -n --type py")` (adjust globs and type as needed).
- Do not enter retry loops with `search_files`. Change strategy (narrow scope or fallback) after the second failure.

This protocol applies to all agent sessions (research, planning, execution, review).

## Testing-phase disclaimer

This framework intentionally changes default agent behavior through custom rules, agents, skills, and optional hooks. Outputs can be unsuitable without review. You are responsible for validating generated changes before applying them in your project. See `LICENSE` for legal terms and limitations.
