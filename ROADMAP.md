# ROADMAP

## Completed

### Tholem-Hermes-Kit Hygiene Cleanup (2026-06-08) — Status: Complete

**Scope:** Kit hygiene / reference classification + canonical relocation for github share. File-ops only. Explicit general-purpose vs narrow classification required in handoffs.

**Evidence (from execution):**
- Execution plan + handoff: `~/.hermes/plans/2026-06-08_194645-tholem-hermes-kit-execution-ready-plan.md` (12 atomic tasks, ls/grep/read validation gates only, full before/after evidence, no git, scope strictly skills/* + references/* + templates/ + this plan)
- RIPER planning artifact: `~/.hermes/plans/2026-06-08_000000-solem-hermes-kit-hygiene-cleanup.md` (milestones 1-11 for pitfall generalization + ref classification + template)
- Reviewer handoff + approve: embedded in execution plan (all gates passed, classification confirmed post-execution, no scope violations)
- Classification lists (general vs narrow): embedded in both plans + duplicated here for self-reference (see below)
- Doc updates: links updated in 2 SKILL.md; hygiene note + governance merge in `skills/bootstrap-project/templates/AGENTS.md`; this ROADMAP.md created as kit self-reference (condensed from planning artifacts per documentation-maintainer lifecycle: planning -> condensed)
- Real post-execution state verified: canonical `skills/references/` holds exactly the 6; narrow untouched in original subdirs; empty `skills/bootstrap-project/references/` left (harmless); no Golem-specific terms in generalized SKILL.md files

**Prior decision context preserved (from innovate checkpoint + guardrails):**
- Innovate Alt2 selected: use `mv` (not cp) for exactly the 6 general-purpose refs to new canonical `skills/references/` (no duplication, true canonical location for github share of reusable kit components). Internal cross-links in the 6 now stale (relative to old subdir) — documented, handed off to doc-maintainer.
- Guardrails enforced: "Never move or delete references without user approval"; explicit 'general-purpose (commit)' vs 'project-specific (untouched)' classification list in every handoff; file-ops-only (no code exec, no testing, no commits); only touch allowed (the 2 SKILL.md for link updates, 1 template, the 6 via mv, new dir, plan); do not touch narrow/project-specific refs even if research flagged some as general (to protect incoming links from narrow/domain refs).
- Github share vs Golem protection: general-purpose refs committed to shareable canonical under `skills/references/` (reusable beyond any one project); project-specific/narrow (e.g. pure Golem game examples) remain untouched in their original `skills/*/references/` locations (e.g. riper-orchestrator/references/ for Golem-specific).
- AGENTS decision (addressing user query): keep sandbox root `AGENTS.md` and kit root `AGENTS.md` untouched (they already match the `templates/AGENTS.md` structure for core governance; retain both for Golem/project-specific context + sandbox context). Template is only for *new* bootstrapped projects. No removal.
- General-purpose vs narrow classification: explicitly included (see lists below). 5 SKILL.md generalized (pitfalls); only 2 had ref links in scope for this relocation phase (riper-orchestrator + bootstrap-project); roadmap-updater + documentation-maintainer SKILL.md untouched (no ref links).
- No duplicate tracking: detailed execution/evidence in `~/.hermes/plans/` (the root cleanup plan + execution-ready); this ROADMAP.md is the minimal condensed self-reference checkpoint for the kit itself (per roadmap-updater + doc-maintainer rules: distill planning artifacts into active reference; planning docs superseded by ROADMAP).
- Staging: Not needed — this was explicit user-requested completed hygiene work (not surfaced from doc audit/candidate items). Direct to Complete per task.

**General-purpose vs narrow classification (verbatim from post-execution handoff, scoped to this hygiene):**

**GENERAL-PURPOSE (commit to canonical `skills/references/` for github share):**
- `skills/references/executor-timeout-prevention.md` (core/process tooling; standalone, no cross)
- `skills/references/browser-post-refactor-verification.md` (core/process tooling; standalone)
- `skills/references/single-file-html-js-syntax-validation.md` (core/process tooling)
- `skills/references/html-embedded-js-refactoring-verification.md` (core/process tooling)
- `skills/references/writing-permissive-governance.md` (bootstrap governance; standalone)
- `skills/references/static-physics-analysis.md` (physics tracing pattern; reusable beyond Golem)

**PROJECT-SPECIFIC / NARROW (untouched per guardrails; stay in original `skills/*/references/` locations):**
- `skills/riper-orchestrator/references/magical-wall-debugging.md` (pure Golem; archive candidate)
- `skills/riper-orchestrator/references/chamber-diff-parsing-patterns.md` (pure Golem tool; archive candidate)
- `skills/riper-orchestrator/references/process-audit-2026-05-16.md` (session-specific Golem audit; archive candidate)
- `skills/riper-orchestrator/references/riper-pitfalls-html-canvas-js-games.md` (domain-specific consolidated pitfalls for canvas/games; narrow, referenced by narrow)
- `skills/riper-orchestrator/references/game-loop-state-debugging.md` (Golem/game state; incoming from narrow/domain)
- `skills/riper-orchestrator/references/hi-dpi-canvas-rendering.md` (canvas rendering; incoming from narrow/domain)
- `skills/riper-orchestrator/references/browser-physics-verification.md` (Golem physics; cross cluster, left for narrow protection)
- `skills/riper-orchestrator/references/one-way-platform-and-entity-landing.md` (Golem entity; cross cluster, left for narrow protection)
- `agents/reviewer-agent/references/slice-execution-review.md` (out of this plan's scope; was "keep minor" in research)

**UNCHANGED (per scope/guardrails):**
- `skills/bootstrap-project/templates/AGENTS.md` (updated only for merge/hygiene note)
- `skills/riper-orchestrator/SKILL.md` and `skills/bootstrap-project/SKILL.md` (links only; no pitfall bodies)
- Sandbox root `AGENTS.md` and kit root `AGENTS.md` (untouched; already match template; retain for Golem/sandbox per user query)
- All narrow refs (as listed)
- `skills/documentation-maintainer/SKILL.md`, `skills/roadmap-updater/SKILL.md` (no ref links to update)
- `skills/references/` (new canonical only; no other creates)
- This plan file (updated only for handoff schema)
- All pitfall generalizations in 5 SKILL.md files (from RIPER phase; no Golem vars remain)

**Note on 6:** Selected as the general-purpose ones safe for canonical (no incoming from narrow/domain refs; research + cross-link analysis). The other "general" from research (e.g. browser-physics, game-loop) left in place to protect narrow links (do not touch narrow).

**Documentation impacts (triggers doc-maintainer):**
- Reference organization changed for github share: canonical `skills/references/` now holds general kit components.
- Internal cross-reference links inside the 6 relocated general refs are now stale (relative paths assume old subdir). Doc-maintainer must audit/fix (e.g. change `references/FOO.md` to `../references/FOO.md` or use canonical from new locations).
- Links from narrow/domain refs were protected (we did not move their targets); no breakage there.
- Bootstrap SKILL.md reference section and riper-orchestrator Session Reference updated; any other docs/ (out of scope) that hardcode old paths will need later sweep.
- This ROADMAP + classification now serves as the canonical record for future hygiene (per special case guardrail in riper-orchestrator/SKILL.md).
- No impact to sandbox/kit root AGENTS.md (untouched, already match template).
- Empty `skills/bootstrap-project/references/` dir left (harmless; not deleted per "no extra").

**Risks noted (open but mitigated):**
- Stale internal cross-links inside the 6 (doc-maintainer later).
- User may veto/adjust/archive more refs post-review (per guardrail).
- Future drift between canonical refs and any other copies (mitigated by classification list + hygiene note + doc-maintainer).
- Sandbox/kit root AGENTS.md kept untouched.

**Handoff with evidence (closes RIPER per orchestrator rules — doc-maintainer + roadmap-updater always after review):**
- All 12 tasks (or prior milestones) executed successfully in strict order. No gate failures. Scope respected. File-ops only.
- Post-execution validation (Task 11 + cross): ls canonical shows exactly 6 files (sorted: browser-post-refactor-verification.md executor-timeout-prevention.md html-embedded-js-refactoring-verification.md single-file-html-js-syntax-validation.md static-physics-analysis.md writing-permissive-governance.md); narrow files confirmed present in original locations; greps confirm ../references/ for the 6 only (no bare old links); hygiene note present in template; placeholders preserved; content of moved/narrow refs intact (head matches pre); no scope creep (explicit checks using full paths); no git commands; patch/sed used for minimal edits only.
- This ROADMAP.md created as minimal kit self-reference (condensed lasting decisions + classification from planning artifacts). Detailed evidence remains in ~/.hermes/plans/ (no duplication in kit).
- Ready for any future doc-maintainer pass on stale links + this as active reference (per doc lifecycle: planning docs superseded by ROADMAP).

(End of hygiene checkpoint. This is the canonical lifecycle surface per roadmap-updater skill. Planning artifacts in ~/.hermes/plans/ are now superseded for kit tracking.)

## Active / Remaining (none from this hygiene; see .hermes/plans for any open)

- Doc-maintainer follow-up (stale cross-links in 6 general refs; audit of any other hardcoded paths) — user-invoked when ready.
- Potential future archive of pure Golem refs (user decision only; guardrail: never without approval).

## Notes
- ROADMAP.md is the canonical for this kit (self-reference). Target projects (e.g. GOLEM_GAME) get one via bootstrap-project skill.
- For full history/evidence of this hygiene: see the two dated plans in `~/.hermes/plans/` (not committed to kit; user-controlled git).
- All changes aligned with AGENTS.md governance, riper-orchestrator special case, and kit guardrails.
