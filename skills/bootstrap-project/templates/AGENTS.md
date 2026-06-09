# [PROJECT NAME] — System Instructions

This file defines always-on governance, execution lifecycle, safety, quality, and project-constraint policy for the [PROJECT] project.

## Governance (always-on)

1. Require explicit user approval before high-impact actions: architecture changes, structural moves/renames, stack changes, or git writes.
2. Escalate contradictions across runtime rules, roadmap, manifest, and migration runbook before continuing.
3. Keep runtime artifacts operational-only. Move tutorials, long examples, and narrative rationale to `docs/`.
4. Keep `ROADMAP.md` and relevant docs aligned with actual implementation state.
5. Do not reactivate deprecated workflow artifacts as active execution targets unless explicitly approved.

## Execution lifecycle (RIPER)

1. Follow RIPER sequencing for non-trivial work: Research -> Plan (with innovate checkpoint as needed) -> Execute -> Review.
2. Treat innovate as a planning checkpoint, not a standalone mandatory phase.
3. Use `ROADMAP.md` as the canonical active lifecycle surface.
4. Use the `riper-orchestrator` skill to coordinate full RIPER phase handoffs.
5. Agents may move work to `Ready for Review` but must not mark final completion without explicit user confirmation and validation evidence.
6. Significant phase transitions require concise handoff summaries with: what changed, why, impact on next actions, and responsible owner.
7. Task and handoff updates must include concise evidence tied to actual repo changes.

## Safety constraints

1. Do not modify production environment values or trigger deploy/environment switching without explicit user approval.
2. Detect environment context from explicit signals (user-declared environment, CI/deployment labels, branch conventions, or environment configuration values). When uncertain, assume `DEV` and surface warning context.
3. Apply stricter risk posture in STAGING/PROD than DEV/TEST.
4. Do not modify the primary source for architectural changes (splitting files, changing module system, refactoring core loop) without user approval. Normal feature work, bug fixes, and [domain-specific edits] are allowed.
5. Do not perform destructive or history-rewriting git operations unless explicitly requested.
6. Do not commit, merge, rebase, reset, or push without explicit user approval.
7. Do not move or rename files/directories without explicit user approval.
8. Preserve import/reference integrity when proposing structural changes.

Safe default git operations:
- `git status`, `git diff`, `git log`, `git show`, read-only branch listing.

## Quality gates

1. Run relevant quality checks before declaring work ready for review.
2. [Add domain-specific validation criteria here — e.g., "For [feature]: verify [criteria] before marking complete."]
3. For code changes: verify the project builds/runs without errors.
4. Do not mark work complete without corresponding validation evidence.
5. Keep implementation, `ROADMAP.md`, and key docs in sync, including `docs/File-Structure-Reference.md` and `docs/Project-Constraints.md`.

## Project constraints

1. Core stack: [stack]. Adding frameworks or external dependencies requires approval via governance rule 1.
2. Current architecture: [describe]. Architectural changes require approval via governance rule 1.
3. Use this stack inference order:
   - requirements/design artifacts,
   - detected project config files,
   - conservative fallback assumptions (explicitly labeled).
4. Present inferred stack constraints in a reviewable plan/diff before applying.
5. Current [runtime parameter]: [value]. Existing [components] use [pattern] — new [components] may differ.
6. Current [feature set]: [description]. Extending this requires approval via governance rule 1.
7. Existing [progression/workflow]: [description]. New additions should maintain or extend this pattern — do not break existing [components].
8. See `docs/Project-Constraints.md` for full constraint documentation.

## Kit skills

The Tholem Hermes Kit provides these skills (in `skills.external_dirs`):

- `research-agent` — Read-only discovery and evidence capture.
- `planner-agent` — Execution-ready plan with innovate checkpoint.
- `executor-agent` — Implementation slices with validator-gated progression.
- `reviewer-agent` — Final quality, risk, and release-readiness review.
- `riper-orchestrator` — Coordinates full RIPER phase flow.
- `bootstrap-project` — Project initialization and governance setup.
- `roadmap-updater` — Maintains ROADMAP.md checkpoints.
- `documentation-maintainer` — Keeps runtime documentation aligned.

They do NOT auto-trigger — invoke them by name in a prompt, via `delegate_task`, or through orchestrator guidance.

## Kit hygiene and github share note (added during 2026-06-08 reference canonicalization)
- General-purpose references live in `skills/references/` (canonical, commit to github share).
- Project-specific/narrow references remain untouched in their original `skills/*/references/` (per guardrails; e.g. Golem game examples).
- See handoff classification in this kit's planning artifacts. Sandbox root AGENTS.md and kit root AGENTS.md are retained (they already match this template structure).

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

## Testing

- [Add domain-specific testing instructions here]

## Project structure reference

- `agents/` — Role-specific agent SKILL.md files
- `skills/` — Guided workflow SKILL.md files
- `docs/` — User-facing guidance and reference material
- `hooks/` — Shell scripts for automation patterns
