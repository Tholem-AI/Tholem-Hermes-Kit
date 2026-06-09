---
name: riper-orchestrator
description: Use when coordinating RIPER phase flow for non-trivial changes and enforcing evidence-first handoffs across research, planning, execution, and review.
version: 1.0.0
author: Tholem Labs
license: MIT
metadata:
  hermes:
    tags: [riper, orchestration, delegation, phases, handoff]
    related_skills: [research-agent, planner-agent, executor-agent, reviewer-agent, bootstrap-project]
---

# riper-orchestrator

## Overview

Coordinate RIPER phase execution using role-specific agents and evidence-first handoffs. This skill guides the parent agent through structured delegation to research, planning, execution, and review phases.

**Important:** The orchestrator is a leaf skill — it cannot call `delegate_task` itself. It provides phase-by-phase instructions that guide the parent agent to invoke the correct subagent at each step.

## When to Use

- Use for non-trivial work that benefits from explicit phase handoffs and checkpoints.
- Use when you need to delegate scoped tasks to subagents with clear role boundaries.
- **Always trigger for multi-file edits, physics/application logic changes, or anything that touches shared state.**
- Don't use for simple tasks (< 20 lines, single file) — just execute directly.

## Trigger phrases (MANDATORY — these are non-negotiable)

When the user says any of the following, you MUST follow the complete RIPER flow with all four agents:

- "full riper" or "riper orchestration"
- "use riper" or "follow riper"
- "use agents" or "use subagents" or "delegate"
- "use the associated skills" or "use all the skills"

These phrases mean the user explicitly wants the full phase flow. Skipping any phase when these are present is a process violation.

## Mandatory close process

After review phase completes and before declaring work done, you MUST:

1. **Load `documentation-maintainer`** — Update ROADMAP.md, docs/File-Structure-Reference.md, docs/Project-Constraints.md, README.md to reflect implementation changes. These are always-on per AGENTS.md governance rules 4, 5, 7.
2. **Load `roadmap-updater`** — Reconcile ROADMAP.md checkpoints with completed work. Add new checkpoints, update status progression, preserve decision context.

This is NOT optional. AGENTS.md governance rule 4 states "Keep `ROADMAP.md` and relevant docs aligned with actual implementation state" and rule 5 states "Keep `docs/File-Structure-Reference.md` aligned." These are always-on governance rules, not conditional tasks.

## Required behavior

1. Trigger scoped research for non-trivial changes.
2. Run innovate checkpoint when alternatives materially affect design.
3. Produce plan milestones with validator gates.
4. Execute implementation in controlled slices.
5. Perform review and documentation continuity checks before closure.

## Phase flow

| Phase | Agent | Parallel? | Notes |
|-------|-------|-----------|-------|
| Research | `research-agent` | Yes | Use multiple researchers for independent discovery slices |
| Innovate checkpoint | `planner-agent` | No | Embedded in planning for non-trivial work |
| Plan | `planner-agent` | No | Produces execution-ready milestones and validation gates |
| Execute | `executor-agent` | Yes | Parallelize only independent workstreams |
| Review | `reviewer-agent` | No | Final quality gate with severity-ordered findings |

## Delegation with Hermes

### Prerequisites

Skills must be discoverable by Hermes for name-based resolution. See INSTALL.md for installation models.

- **Model B/C (registered skills):** Use skill names directly in `delegate_task` goals (e.g., `"Use the research-agent skill..."`).
- **Model A (per-project, no registration):** Include skill content inline or reference by path.

### Registered skills (Model B/C)

Use `delegate_task` to invoke agent skills. Each agent skill is loaded via the `goal` field with explicit context:

```
delegate_task(
    goal="Use the research-agent skill to investigate [scoped question]",
    context="[file paths, error messages, project structure]",
    toolsets=["terminal", "file", "search", "web"]
)
```

For parallel execution of independent slices:

```
delegate_task(
    goal="Use executor-agent to implement [slice A] and [slice B] in parallel",
    tasks=[
        {"goal": "Execute slice A...", "context": "...", "toolsets": [...]},
        {"goal": "Execute slice B...", "context": "...", "toolsets": [...]}
    ]
)
```

### Per-project skills (Model A — no registration)

When skills are not registered in `skills.external_dirs`, provide instructions inline:

```
delegate_task(
    goal="Follow the research-agent instructions: $(cat /path/to/project/agents/research-agent/SKILL.md) and investigate [scoped question]",
    context="[file paths, error messages, project structure]",
    toolsets=["terminal", "file", "search", "web"]
)
```

## Handoff schema

Each phase transition produces a handoff:

```markdown
phase: <research|plan|execute|review>
inputs:
  - <upstream artifact or decision>
decision: <what was selected, changed, or validated>
evidence:
  - <file path, command output, or verification artifact>
open_risks:
  - <remaining risk or unresolved blocker; use [] when none>
```

## Parallel trigger phrase template

Use this phrase when execution slices are independent:

```text
Execute approved slices in parallel using executor-agent only for independent modules (<sliceA>, <sliceB>); keep shared-state work sequential; return one handoff per slice using phase/inputs/decision/evidence/open_risks, then run reviewer-agent on merged outputs.
```

## Guardrails

- Skip innovate checkpoint only for explicitly trivial changes.
- Keep phase outputs concise and machine-auditable.
- Escalate policy contradictions before execution continues.

## Common Pitfalls

1. **Skipping research for non-trivial work** — If the change affects multiple modules or has unknown coupling, research first.

2. **Code review discrepancy detection** — When implementing recommendations from an external analysis document (code review, audit, etc.), the research agent MUST verify each claim against the actual current code. The review may be based on a stale version, contain errors, or reference already-fixed issues. Example: a code review flagged `solid() || false` at L694 but the current code had no such pattern — either it was fixed earlier or the review was wrong. Never implement a recommendation without confirming it still applies. Report discrepancies to the user before executing.

3. **Skipping RIPER when explicitly asked** — If user says "full riper" or "use agents," every phase must run. Self-executing without delegation is a process violation.

4. **Skipping documentation close** — `documentation-maintainer` and `roadmap-updater` are ALWAYS invoked after review completes. AGENTS.md governance rules 4, 5, 7 make this mandatory. Failing to update ROADMAP.md, File-Structure-Reference.md, or Project-Constraints.md after significant changes leaves the project in a drifted state.

5. **Skipping agent delegation** — Using research-agent but not planner-agent, executor-agent, or reviewer-agent is incomplete RIPER. All four agents are required unless the user explicitly says to skip a phase.

6. **Parallelizing coupled slices** — Shared state, schema coupling, and migrations must remain sequential.

7. **Missing handoff schemas** — Every phase boundary must produce a complete handoff. Missing evidence blocks closure.

8. **Not running innovate checkpoint** — Non-trivial changes require at least 2 alternatives considered. Document the skip if truly trivial.

9. **Agent timeout (executor/planner/reviewer)** — Subagents have a configurable timeout (default 1200s, config: `delegation.child_timeout_seconds`). Executor and planner commonly timeout on large files (>1600 lines, >500 output lines). Reviewer-agent can also timeout when doing thorough code audits. PREVENTION: (a) split complex execution into multiple sequential delegate_task calls — each handling a focused slice rather than one monolithic executor, (b) split independent tasks into parallel subagents while keeping sequential chained, (c) use `patch()` for structural reorganizations instead of `write_file()` — smaller atomic patches are faster and safer, (d) for reviewer, scope the review goal tightly (specific file, specific concern) rather than open-ended "review everything", (e) for multi-patch tasks (>5 patches) to a single large file, consider splitting into 2 executor calls (e.g., structure/CSS/HTML in one, JS logic in another). CONCRETE TRIGGER: when the plan has 4+ independent groups or 12+ patches to one file, split into 2 executor calls BEFORE delegating. RECOVERY if timeout: (a) check what code changes were already applied, (b) verify changes directly with validation tools (static analysis tool --strict, browser load test, JS syntax check), (c) as LAST RESORT self-execute remaining work — prefer re-delegating a smaller focused slice over orchestrator self-execution. Validation evidence from direct tool use is acceptable substitute for a timed-out reviewer report. PLANNER-SPECIFIC RECOVERY: When planner-agent times out but research-agent already produced complete evidence (file paths, code structure, existing patterns), skip the planner and have the orchestrator self-execute the planning step. Research findings are sufficient inputs to generate implementation code directly — a formal planning document is redundant when research already answered "what exists," "what needs to change," and "how to do it."

10. **Executor misses shared-state edge cases** — When modifying a shared application state variable (animationState, transitionFlag, appState), the executor typically only checks the callers in the immediate scope. The reviewer-agent is REQUIRED to catch callers outside that scope. NEVER skip the review phase for loop or shared state changes — this is the single highest-yield review target. See `references/game-loop-state-debugging.md` for the grep-based caller-audit technique. Concrete examples from canvas/game work are documented in the domain-specific reference below.

11. **Delegation timing — delegate early, not late** — User correction: "why arnt you deligating you will run out of context." When the orchestrator self-executes patches (e.g., finishing a slice that the executor partially completed), it consumes context tokens that could have been used for subsequent phases. RULE: if a task involves 5+ patches to a large file, delegate the entire batch to an executor-agent rather than doing 2-3 patches yourself and hoping to delegate the rest. Self-execution should only happen when the remaining work is genuinely small (<3 patches) or when all delegation paths have been exhausted.

12. **Duplicate const declarations in constant refactoring** — When the executor creates new `const` declarations (renaming, consolidating, or moving constants), it commonly does NOT check if the target name already exists elsewhere in the file. Result: duplicate `const` declarations causing JS `SyntaxError: Identifier already declared`. FIX: before adding any `const` declaration, run `grep -n '^const TARGET_NAME|let TARGET_NAME'` to find ALL existing definitions. If found, use the existing declaration and skip the new one. This applies to any refactoring that renames, moves, or creates constants — always audit for existing definitions first.

13. **Secondary reference docs have stale cross-references** — When updating documentation for a change, the plan typically names primary docs (ROADMAP.md, Project-Constraints.md) but misses secondary reference docs that also reference the changed concepts. These can have 20+ stale references. FIX: the documentation audit must grep ALL `.md` files: `grep -rn 'SEARCH_TERM' --include='*.md' .` after executing changes. Include grep of removed names across all `.md` files (including the game pitfalls reference when relevant) as a final validation step in every RIPER close process.

14. **browser_console TDZ with repeated `const`/`let` declarations** — Each `browser_console` call reuses the same execution context. `const` or `let` declarations from a previous call remain and cause "Identifier already declared" errors on subsequent calls. WORKAROUND: wrap multi-statement console code in an IIFE: `(function(){ ... return result; })()`. This avoids TDZ from previous turns. ALTERNATIVE: use `var` or avoid named variables by chaining expressions. This error is a browser_console session artifact, not a codebase bug.

15. **JS syntax validation for single-file HTML apps** — `node --check` on app.html fails because HTML contains CSS, text nodes, and title content that node treats as JS. CORRECT extraction: use Python regex to extract only `<script>` block content. Then `node --check /tmp/check.js`. DO NOT use blanket tag stripping — it leaves CSS/text in the stream and produces misleading errors.

16. **Kit cleanup: metadata and cross-references survive body patches** — When generalizing SKILL.md files by patching pitfall bodies, the executor commonly misses project-specific terms in Session Reference descriptions, section headers, and inline notes. VERIFY after cleanup: (a) `grep -rn 'OLD_TERM' --include='SKILL.md' .` catches terms in descriptions, not just pitfalls, (b) every `references/xxx.md` link in SKILL.md must actually exist on disk, (c) check the Session Reference section specifically. After hygiene involving game terminology, also verify links and terms in `references/riper-pitfalls-html-canvas-js-games.md`.

17. **Cross-reference audit after file renames** — When reference files are renamed during cleanup, all SKILL.md files (and the game-pitfalls reference) that reference the old name become stale. FIX: after renaming, `grep -rn 'old-filename' --include='SKILL.md' --include='*.md' .` (including the references/ subdir) to find every pointer and update it.

## Domain-Specific Pitfalls (HTML Canvas / JS Games)

The following pitfalls (originally items 9–35, 39, 42 and related examples) are highly specific to HTML Canvas 2D rendering, fixed-timestep game/animation loops, entity physics and stacking, grid-based level data with custom parsers, phase/sequence-driven narrative and UI, Hi-DPI scaling + wrapper transforms, RTL text in canvas, caption timing/pacing, glow/oscillation math, rAF lifecycle, keyboard edge detection, and single-file HTML+JS+CSS app patterns.

**They have been extracted and thematically consolidated (with cross-references to detailed technique docs) into:**

**`references/riper-pitfalls-html-canvas-js-games.md`**

When the work involves canvas, games, interactive demos, cinematic sequences, or similar real-time visual + physics systems, load or quote relevant sections from that reference during research, planning, execution, and especially review. This keeps the core `riper-orchestrator` SKILL.md lightweight and broadly applicable while preserving the institutional knowledge.

See also the "Special case: Kit hygiene / reference classification tasks" section below for rules that apply when performing this kind of extraction or reorganization on the kit itself.

## Session Reference

### Core / Process & Tooling References
- `../references/executor-timeout-prevention.md` — prevent and recover from executor-agent timeouts on large file rewrites
- `../references/single-file-html-js-syntax-validation.md` — extract and validate embedded JS syntax in single-file HTML apps using node --check
- `../references/browser-post-refactor-verification.md` — verify single-file HTML app integrity after refactoring (function counts, state, JS syntax)
- `references/process-audit-2026-05-16.md` — historical process notes
- `references/file-search-protocol.md` — mandatory protocol for reliable use of `search_files` (regex escaping, file_glob, path narrowing, low limits, immediate terminal fallback on zero results or repeated failure). Applies to all RIPER phases. See also the kit hygiene special case below.

### Canvas / Game / Interactive Animation References
- `references/riper-pitfalls-html-canvas-js-games.md` — **consolidated domain-specific pitfalls** extracted from this SKILL.md (load selectively for canvas/game work only)
- `references/game-loop-state-debugging.md` — audit all callers when modifying shared application state variables
- `references/hi-dpi-canvas-rendering.md` — coordinated Hi-DPI canvas rendering pattern (backing store, layout size, context transform)
- `references/browser-physics-verification.md` — frame-by-frame physics testing, collision function probing, and separate-axis collision debugging patterns
- `../references/static-physics-analysis.md` — source-code tracing of physics bugs when browser vision unavailable (off-by-one, boundary conditions, collision cycles)
- `../references/html-embedded-js-refactoring-verification.md` — verify JS syntax, old pattern elimination, and new pattern presence for single-file HTML apps after multi-slice refactoring
- `references/chamber-diff-parsing-patterns.md` — grid parser specifics (see the canvas pitfalls reference for context)
- `references/magical-wall-debugging.md`
- `references/one-way-platform-and-entity-landing.md`

- [ ] Research phase completed with evidence-backed findings
- [ ] Innovate checkpoint run (or skip declared with justification)
- [ ] Plan includes ordered tasks, validation gates, and dependency constraints
- [ ] Execution slices completed with captured evidence
- [ ] Review findings ordered by severity with release recommendation
- [ ] Documentation continuity verified
- [ ] All handoff schemas are complete

## Special case: Kit hygiene / reference classification tasks (added 2026-06-08)
When the task is cleaning or reorganizing the Tholem Hermes Kit itself:
- Execution must be scoped to "file operations only".
- Git, commit decisions, and final reference selection are always user-controlled.
- Every handoff must contain an explicit "general-purpose (commit)" vs "project-specific (untouched)" classification list.
- Never move or delete references until the user approves the final list post-review.
Future agents performing hygiene on workflow skills should proactively watch for this bloat signal and apply the same extraction. See also `hermes-agent-skill-authoring` for the class-level guidance on skill size and references/ splits.

**Observed tool and execution patterns (2026-06 kit hygiene under full RIPER)**

During the reference classification + canonical relocation hygiene on the Tholem-Hermes-Kit (using the full associated skills: research-agent, planner-agent, executor-agent, reviewer-agent, documentation-maintainer, roadmap-updater):
- `search_files` frequently returned 0 results / empty matches for valid content (references/ mentions in SKILL.md, specific ref filenames, AGENTS patterns, structure keywords) even with path/file_glob limits. This is common on /mnt/ WSL mounts and git-heavy kit trees. **Always parallel with terminal** (`grep -rn`, `find ... -prune .git`, `ls`, combined with `read_file` offset/limit) for all discovery, cross-ref audits, and post-edit verification. Never rely on search_files "no matches" alone.
- `patch` tool often failed with "path required" parse errors or injected "LINE|CONTENT|" prefixes when old_string came from read_file output. Recovery: fall back to `terminal` `sed -i 's|clean-old|clean-new|g' file`, then immediately re-verify with `grep -n`, small `read_file`, and the plan's ls/grep/read gates.
- Detailed plans/handoffs/evidence land in `~/.hermes/plans/` (Hermes-managed). Condense lasting decisions, the explicit classification lists, and structure changes into in-kit `ROADMAP.md` (create if absent) + updates to `docs/README.md` / `README.md` via the mandatory close skills.
- Every handoff (research, plan, execute, review) + final must embed the full explicit lists: **GENERAL-PURPOSE (commit to canonical `skills/references/` for github share)** vs **PROJECT-SPECIFIC / NARROW (untouched per guardrails)**. This was executed across all phases and is now reinforced.

See `references/kit-hygiene-tool-fallbacks.md` for the full concrete patterns, commands, and examples from the session. Apply them on future kit hygiene work to stay compliant with file-ops-only guardrails and the target class-level + references/ library shape.

**Example of pitfalls consolidation (2026-06 session):** User flagged that the Common Pitfalls section had become dominated by a huge number of HTML canvas / single-file JS game specifics (RTL text, Hi-DPI coordination, sequenceState phases, narrative pacing requiring 3s+ hold, gravity-drift collision false positives, grid parser IIFE ordering, rAF lifecycle, etc.) that are "unlikely to arise in development not involving a html canvas/js game." 

Action taken (following the target library shape of class-level SKILL.md + references/ dir):
- Classified items into general-process (1-17 kept, cleaned duplicates/repeats) vs domain-specific.
- Extracted the ~30 domain items to a new `references/riper-pitfalls-html-canvas-js-games.md` (thematically grouped: Grid/Level/Static Analysis, Entity Physics, Rendering/Phases, Timing/Narrative, Game Loop/Input, Debugging).
- Added concise "Domain-Specific Pitfalls (HTML Canvas / JS Games)" section in the main SKILL.md with pointer + "when to load the ref".
- Reorganized Session Reference into Core/Process vs Canvas/Game categories, listing the new ref at the top of domain.
- In the change itself, applied the required classification (general-purpose: leaner core skill + extraction pattern now documented here; project-specific: the detailed game pitfalls content and technique refs left untouched).

Future agents performing hygiene on workflow skills should proactively watch for this bloat signal and apply the same extraction. See also `hermes-agent-skill-authoring` for the class-level guidance on skill size and references/ splits.
