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
- **Always trigger for multi-file edits, physics/gameplay changes, or anything that touches shared state.**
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
2. **Skipping RIPER when explicitly asked** — If user says "full riper" or "use agents," every phase must run. Self-executing without delegation is a process violation.
3. **Skipping documentation close** — `documentation-maintainer` and `roadmap-updater` are ALWAYS invoked after review completes. AGENTS.md governance rules 4, 5, 7 make this mandatory. Failing to update ROADMAP.md, File-Structure-Reference.md, or Project-Constraints.md after significant changes leaves the project in a drifted state.
4. **Skipping agent delegation** — Using research-agent but not planner-agent, executor-agent, or reviewer-agent is incomplete RIPER. All four agents are required unless the user explicitly says to skip a phase.
5. **Parallelizing coupled slices** — Shared state, schema coupling, and migrations must remain sequential.
6. **Missing handoff schemas** — Every phase boundary must produce a complete handoff. Missing evidence blocks closure.
7. **Not running innovate checkpoint** — Non-trivial changes require at least 2 alternatives considered. Document the skip if truly trivial.
8. **Agent timeout (executor/planner/reviewer)** — Subagents have a configurable timeout (default 1200s, config: `delegation.child_timeout_seconds`). Executor and planner commonly timeout on large files (>1600 lines, >500 output lines). Reviewer-agent can also timeout when doing thorough code audits. PREVENTION: (a) split complex execution into multiple sequential delegate_task calls — each handling a focused slice (dead code removal, structural reorg, redundancy fixes, docs) rather than one monolithic executor, (b) split independent tasks into parallel subagents while keeping sequential chained, (c) use `patch()` for structural reorganizations instead of `write_file()` — smaller atomic patches are faster and safer, (d) for reviewer, scope the review goal tightly (specific file, specific concern) rather than open-ended "review everything", (e) for multi-patch tasks (>5 patches) to a single large file, consider splitting into 2 executor calls (e.g., structure/CSS/HTML in one, JS logic in another) — 8 patches to a 2000-line file took 463s in a single executor. CONCRETE TRIGGER: when the plan has 4+ independent groups or 12+ patches to one file, split into 2 executor calls BEFORE delegating — don't wait for a timeout to realize it's too many. CONCRETE TRIGGER: when the plan has 4+ independent groups or 12+ patches to one file, split into 2 executor calls BEFORE delegating — don't wait for a timeout to realize it's too many. RECOVERY if timeout: (a) check what code changes were already applied, (b) verify changes directly with validation tools (chamber_diff.py --strict, browser load test, JS syntax check), (c) as LAST RESORT self-execute remaining work — prefer re-delegating a smaller focused slice over orchestrator self-execution. Validation evidence from direct tool use (chamber_diff, browser_console) is acceptable substitute for a timed-out reviewer report. PLANNER-SPECIFIC RECOVERY: When planner-agent times out but research-agent already produced complete evidence (file paths, code structure, existing patterns), skip the planner and have the orchestrator self-execute the planning step. Research findings (existing code analysis, API compatibility checks, constraint verification) are sufficient inputs to generate implementation code directly — a formal planning document is redundant when research already answered "what exists," "what needs to change," and "how to do it." This is NOT skipping planning; it is recognizing that research output already contains the plan's inputs.
9. **Executor misses shared-state edge cases** — When modifying a shared game loop state variable (screenFade, transitioning, gameState), the executor typically only checks the callers in the immediate scope. The reviewer-agent is REQUIRED to catch callers outside that scope (e.g., `transitionEnding()` also set `screenFade=1` but wasn't in the executor's task). NEVER skip the review phase for game loop or shared state changes — this is the single highest-yield review target. See `references/game-loop-state-debugging.md` for the grep-based caller-audit technique.
10. **chamber_diff.py parsing patterns** — When implementing chambers, `tools/chamber_diff.py --strict` uses regex patterns that require specific code formatting. The executor often writes idiomatic JS that the parser cannot match. Required formatting: (a) y-loop column fills must use literal numbers — `g[y][24]=WALL` works, `g[y][w-1]=WALL` does NOT match `for_loop_y`, (b) multi-statement y-loops need braces: `for(let y=0;y<h;y++){g[y][0]=WALL;g[y][24]=WALL;}`, (c) loop bounds must be literal digits, not expressions. Without matching these patterns, --strict reports false mismatches even when the grid is correct.
11. **chamber_diff.py parser bug: numeric column literals** — The `multi_for_y` handler (line ~357) only recognized `0` and `w-1` as column expressions, NOT numeric literals like `24`. FIX: add `int(col_expr)` fallback so `g[y][24]` is parsed. If --strict shows mismatches on boundary walls despite correct code, check whether the parser is skipping `g[y][24]` entries.
12. **Validation warnings vs implementation errors** — `chamber_diff.py --strict` reports design-level warnings (spawn has no floor below, pit has AIR neighbor) as ERRORs. These are structural notes about the grid design, NOT tile-placement errors. "0 tile mismatches" means the implementation is correct — the warnings are about the level design itself. When the user says "implement exactly as defined, do not question design choices," treat these warnings as informational only.
13. **IIFE construction order: AIR overrides must precede tile placement** — In the 9-step convention, boundary walls (Step 1) set WALL everywhere. AIR override loops (e.g., `for(let x=8;x<=23;x++) g[13][x]=AIR`) clear floor areas. Special tiles (CRACKED, PUSH_SPAWN, GOLEM_SPAWN) then place on top. If AIR runs AFTER tile placement, it wipes out those tiles. The fix: put AIR override loops BEFORE special tile assignments within Step 7. Verify with `chamber_diff.py --strict` — missing tiles show as "expected X, got AIR". Example bug: Chamber 3 row 13 had CRACKED/PUSH_SPAWN placed before AIR loop, so the AIR loop overwrote them, leaving row 13 with only PIT/MAGICAL_WALL/boundary wall — the CRACKED-PUSH_SPAWN-CRACKED pattern was invisible until browser JS inspection revealed row 13 was empty where tiles should be.
14. **Single-entity to array-iteration conversion: audit return/continue** — When converting single-entity patterns (e.g., `PB`) to array iteration (`PBlocks[]`), `return` statements in the original code exit the entire function, not just skip one entity. After wrapping logic in `for(const pb of PBlocks)`, change `return` to `continue` where the intent is "skip this entity and check the next." Example: `resolvePushBlockCollision` had `if(isOnTop) return` which correctly skipped a single PB but would incorrectly exit the loop entirely when multiple blocks exist — the fix requires `if(isOnTop) continue`. Audit ALL control flow statements (return, break, early-exit guards) when converting to loops.
15. **Grid-construction verification before applying code** — Before patching golem.html with new chamber IIFE code, simulate the grid construction in Python to verify it matches the target design. Use the same tile constants and step ordering as the JS code would use. This catches off-by-one errors (WALL loop bounds), missing overrides (row AIR before tile placement), and incorrect step ordering. Example: Chamber 4 implementation caught two bugs via Python simulation — (a) row 10 WALL loop used `x<=21` instead of `x<=22` (missing one WALL tile), (b) row 13 had no AIR override so boundary WALL loop left entire row as WALL instead of open floor. Both bugs would have been invisible in a visual browser test but caused real gameplay issues. Run `chamber_diff.py --strict` AFTER applying the fix to confirm 0 mismatches, but use Python simulation BEFORE applying to catch errors early.
16. **Recursive propagation in stacked/chained entities** — When entities can stack or chain (blocks on blocks, riders on supports), a single-level propagation function only affects direct neighbors. Effects must propagate recursively to reach entities 2+ levels deep. Pattern: after applying displacement/effect to a dependent entity, recursively call the propagation function on that entity with the same parameters. Example: `moveBlockRiders(pb, dx)` only moved blocks directly on `pb`'s top surface — blocks on top of those riders stayed stationary. Fix: add `moveBlockRiders(ob, dx)` after `ob.x += dx` so the displacement cascades up the stack. Safety: existing guards (`if(!dx) return`, self-skip, acyclic direction) prevent infinite recursion. Max depth bounded by entity array length. ALWAYS audit: can entities in this system form chains or stacks deeper than 2? If yes, propagation must be recursive.

17. **Cascade-rendering overlap in conditional blocks** — When rendering uses cascading `if(state >= N)` guards (e.g., `endingBeat >= 1`, `endingBeat >= 2`, etc.), ALL earlier blocks also execute when `state >= N+1`. Text or UI elements at the same screen position in different beat blocks will OVERLAP. Example: beat 3 message at `H-65` overlapped with beat 4 text also at `H-65` because both `endingBeat >= 3` and `endingBeat >= 4` were true. Fix: add upper-bound guards (`endingBeat >= 3 && endingBeat < 4`) or ensure each beat's elements use distinct positions. ALWAYS check: when beat N adds text/UI, do any earlier beats also render at that same coordinate?

18. **Hebrew RTL text on Canvas 2D** — Canvas `fillText()` does not automatically handle RTL scripts. Hebrew text rendered without `ctx.direction = 'rtl'` will display LTR (reversed letter order). For אמת (EMET), this renders as Tav-Mem-Aleph visually instead of the correct Aleph-Mem-Tav. Fix: set `X.direction = 'rtl'` before every `fillText()` call that renders Hebrew (or other RTL) text. Apply this to: glyph tile rendering, HUD displays, orbit animations, and ending sequences. Note: mixed LTR/RTL strings (e.g., `"Name: א ○"`) depend on browser Bidi algorithm — generally works in Chrome/Edge but may differ in Firefox/Safari.

    **CRITICAL: `X.direction` is a persistent context property.** Once set to `'rtl'` for Hebrew, ALL subsequent `fillText()` calls render backwards — including English text — until explicitly reset. English messages after Hebrew rendering will show reversed punctuation (periods at start, text truncated at end). Fix: set `X.direction = 'ltr'` before every English `fillText()` call that follows any RTL rendering in the same frame. Common miss: the message overlay render block had no direction reset after the Hebrew HUD rendered RTL earlier in the same render function, causing "Clay reforms..." to display as "...Clay reform". Audit pattern: grep for `X.direction` — every RTL set needs a matching LTR reset on the next English text path.

19. **Gate visual effects, not physics — for oscillation/spam bugs** — When a visual effect (particles, sounds, screen shake) spams due to physics oscillation (gravity micro-fall, sub-pixel jitter), DO NOT fix the underlying physics unless the physics itself is wrong. Instead, gate the visual effect so it only fires on genuine state transitions. Pattern: compare previous-position to current threshold with strict inequality. Example: push-block landing particles spawned every frame because gravity oscillation kept `P.vy > 0` true. Fix was `const justLanded = prevY + P.h < pb.y` (strict, not `<=`) — only spawn when feet were actually above the surface, not when already resting. This avoids touching collision, snap tolerance, onGround, coyote time, dash charge, push eligibility — all of which depend on the existing physics behavior. The oscillation can remain invisible; the symptom is cosmetic only.

20. **Executor SVG corruption on large inline content** — When the executor-agent inlines large SVG files (multi-kilobyte path data), it can produce massive data duplication — repeating path segments hundreds of times (e.g., `.037-1.196-.074-2.392` repeated 20+ times), inflating the SVG from ~7KB to ~9KB. The output passes JS syntax checks but renders as visual artifacts. ALWAYS verify inlined SVG by: (a) comparing path count and character length against the source file, (b) grep-checking for repetition patterns like `grep -c 'repeated-segment'`, (c) comparing the inlined SVG block character count to the original file size. Pattern: original Logo_Full_Color.svg was 6769 bytes; corrupted version was 9050 chars with 2200 bytes of duplicated garbage.

21. **Render guard overreach on state flags** — When adding `gameState` guards to render functions, the executor commonly over-includes states. Example bug: `if(gameState==='title' || gameState==='paused') { hudBar.style.display='none'; }` hid the HUD during pause because `togglePause()` never restores it — HUD only returned via `startGame()` or page refresh. FIX: each guard must match its OWN state only (`if(gameState==='title')`). REVIEWER CHECK: for every `style.display='none'` guard, verify that a corresponding `style.display='flex'` (or original value) exists in ALL exit paths from that state, not just one. If state A sets `display:none`, every transition FROM state A must restore it — otherwise the UI element is permanently hidden until a different state that happens to restore it.

22. **rAF lifecycle mismatch in reset/start pairs** — When a `resetGameState()` function cancels `requestAnimationFrame` (`cancelAnimationFrame(animFrameId)`), the function that starts gameplay MUST re-schedule the loop. The executor typically writes the reset function correctly but forgets that `startGame()` needs `animFrameId = requestAnimationFrame(loop)`. SYMPTOM: game screen freezes on the last rendered frame after pause -> menu -> start again — no console errors, no visible crash, just a static image. FIX: add `animFrameId = requestAnimationFrame(loop)` to `startGame()`. OPTIONAL OPTIMIZATION: guard the loop function so it only reschedules during active states (`if(gameState==='playing'||gameState==='paused') animFrameId = requestAnimationFrame(loop)`) — this prevents the loop from running behind a title screen overlay. REVIEWER CHECK: whenever resetGameState cancels rAF, grep for all callers of startGame() and verify each one re-schedules the loop.

23. **Redundant double-reset in chained calls** — When one function calls another that also resets state (e.g., Play Again calls `resetGameState()` then `returnToMenu()`, which also calls `resetGameState()`), the double call is safe (operations are idempotent) but wasteful. Prefer having the inner function own the reset responsibility and letting callers just invoke it once.

24. **CSS-only changes still need full RIPER when requested** — Even when the change is purely CSS (responsive scaling, theming, layout), the user-triggered "full riper" phrase requires all four agents. Research is still valuable (examines existing CSS rules, HTML structure, overlay positioning, existing constraints). Execution is typically `patch()` calls — fast and safe. Review catches over-engineering: unnecessary `calc()` for non-existent borders, redundant `object-fit` on `<canvas>` (already handled by `width:100%; height:auto`), or missing scaling on sibling elements (HUD bar, wrapper container). Pattern: the spec often gives a minimal rule (`canvas { max-width: 100vw }`) but the actual implementation needs the full container hierarchy (`#game-wrapper`, `#hud-bar`, `#game-shell`, `canvas`) to scale together. Always research the complete element tree, not just the target selector. For Hi-DPI canvas rendering, see pitfall #26 and `references/hi-dpi-canvas-rendering.md`.

25. **`transform: scale()` requires unitless values — viewport `calc()` returns `none`** — CSS `transform: scale(min(calc(100vw / 800), calc(100vh / 512)))` does NOT work in any browser. `scale()` requires unitless numbers, but `calc(100vw / 800)` produces a CSS `<length>`, not a `<number>`. The browser silently rejects it and returns `none` (identity transform). WORKAROUND: use JS to compute the scale factor and set `element.style.transform = 'scale(' + factor + ')'` — `window.innerWidth / 800` produces a unitless JS number. Also consider: the spec's CSS-only approach (e.g., `max-width: 100vw` on canvas) may only scale one element, missing siblings (HUD bar, overlays). A JS `transform: scale()` on a wrapper parent scales everything uniformly. VERIFICATION: test `transform: scale(calc(100vw / 800))` in browser console via `getComputedStyle()` — if it returns `"none"`, the browser does not support it and JS fallback is required.

26. **Hi-DPI canvas rendering requires 3 coordinated changes** — To render a canvas at 2x internal resolution for crisp pixels, three things must change together: (a) backing store: `C.width = W * s; C.height = H * s;`, (b) layout size: `C.style.width = W + 'px'; C.style.height = H + 'px';` (keeps CSS box at original dimensions), (c) context transform: `X.setTransform(s, 0, 0, s, 0, 0);` inside the render function. MISSING ANY ONE causes visual artifacts. COORDINATION with wrapper scaling: wrapper handles viewport fit, Hi-DPI handles rendering sharpness — they are INDEPENDENT. For screen-filling games (no letterboxing), use `s = Math.min(2, Math.max(1, window.devicePixelRatio || 1))` for internal scale and keep wrapper on fractional scaling. Integer viewport snap (`Math.floor(Math.min(innerWidth/W, innerHeight/H))`) creates letterboxing — the game does NOT fill the screen. CRITICAL: setting `C.width` / `C.height` clears canvas AND wipes ALL context state — re-apply `setTransform` each frame. Sentinel initialization: use `var _dpiScale = 0` (not `1`) so the first `applyScale()` call always runs — if initialized to the expected first value, the early-return guard skips setup entirely.

27. **`browser_press` may not produce correct `e.code` values** — When testing keyboard-dependent features (pause toggle, ability activation), `browser_press({key: 'p'})` may dispatch `'KeyP'` or just `'p'` depending on browser/shift state. The game uses `e.code` (e.g., `'KeyP'`, `'KeyT'`) not `e.key`. If browser keyboard testing fails, use `browser_console` to directly call the JS function (e.g., `togglePause()`) or manually set `keys['KeyP'] = true` and force a fresh edge detection cycle.

28. **Reviewer context must include user-facing requirements** — When delegating to reviewer-agent, the goal/context MUST explicitly state visual/UX constraints like "game must fill the screen," "no letterboxing," or "must preserve existing scroll behavior." The reviewer approves technically correct code that violates unstated UX goals. Example: reviewer approved integer-snap scaling that letterboxed because "must fill screen" was only in user expectations, not in the review context. FIX: include a "User-facing requirements" section in review delegation context.

29. **Narrative text pacing — reviewer validates math, not readability** — When implementing caption/fade timing for narrative text in games or canvas apps, the reviewer-agent will verify that fadeIn/hold/fadeOut values are mathematically consistent and non-conflicting, but will NOT flag that 60-frame hold (1 second) is unreadable for multi-word sentences. USER CORRECTION: "messages fade in and out FAAR too quickly, humans can't read it, slow it down A TON, player needs 3 seconds for each one at LEAST." RULE OF THUMB: minimum 180 frames (3 seconds) hold time at full opacity for any narrative caption longer than a few words. Use a dedicated captionAlpha helper with configurable timing: `captionAlpha(frame, start, fadeIn, hold, fadeOut)` — decouples caption visibility from visual beat state. Stagger multiple lines (offset start frames) so they hand off smoothly rather than appearing simultaneously. Always include the hold duration in review context so the reviewer can flag unrealistic reading times.

30. **Frame-count constant scaling formula — proportional, not absolute** — When converting frame-based timing to a fixed-timestep system with configurable Hz, the formula for derived constants must preserve real-world duration. WRONG: `Math.ceil(3 * simHz)` (produces 720 ticks at 240 Hz — 3 seconds of ticks, not the original 180 frames at 240 Hz which was 0.75 seconds). WRONG: `Math.ceil(3 * simHz / 60)` (produces 12 ticks — 50ms, far too fast). CORRECT: `Math.ceil(base_value * (simHz / BASE_HZ))` — e.g., `Math.ceil(180 * (simHz / 240))`. At 240 Hz: 180 ticks (0.75s, original). At 144 Hz: 108 ticks (0.75s, same real-world duration). The ratio `simHz / BASE_HZ` scales proportionally. Always verify: the real-world duration in milliseconds must be identical across modes. Formula: `real_ms = (base_value / BASE_HZ) * 1000`. If you convert to seconds first (`3 * simHz`), you're computing "seconds worth of ticks at the new rate" which is 40× the original intent when BASE_HZ=240.

31. **TDZ (Temporal Dead Zone) with const-derived variables** — When derived `let` variables are initialized from `const` base constants declared later in the file, JS throws "can't access lexical declaration before initialization." Example: `let ANIM_TOTAL_ACTUAL = ANIM_TOTAL_FRAMES;` at line 129, but `const ANIM_TOTAL_FRAMES = 90;` at line 606. FIX: inline the default values directly (`let ANIM_TOTAL_ACTUAL = 90;`) or reorder declarations so base constants precede derived variables. The executor commonly copies the base constant name into the derived initializer without checking declaration order — always verify with `grep -n 'const ANIM_TOTAL_FRAMES'` before applying. This is a runtime crash, not a syntax error — `node --check` passes but the browser throws on load.

32. **Exclusive beat rendering creates choppy transitions** — When converting cascading `if(endingBeat >= N)` to exclusive `if(endingBeat === N)` to fix caption overlap (see pitfall #17), visual elements that should persist across beats (background, golem sprite, persistent stats) may disappear. Pattern: beats 1-4 use `===` for exclusive caption/glyph rendering, but beats 5-6 use `>=` so stats and buttons persist. Always audit: does each beat's visual element need to persist to later beats, or is it truly beat-scoped? For smooth cinematic sequences, consider overlap windows (e.g., render beat N captions during beat N+1 with fading alpha) instead of hard exclusivity.

33. **Persistent captions need `>=` guard + fade-in-only** — When narrative text should persist through the end of a sequence (not fade out), use `endingBeat >= N` (not `=== N`) AND a fade-in-only alpha: `Math.min((endSec - start) / fade_duration, 1)`. The `captionAlphaSec()` helper fades in AND out — it will cut off text that extends past the next beat boundary. Example bug: ibis line #3 started at 12.5s with `endingBeat === 4`, so it was cut off at 14.0s when beat 5 began — it never completed its display cycle. FIX: change guard to `>=` and replace `captionAlphaSec()` with simple fade-in clamp. REVIEWER CHECK: for each caption, ask "should this text remain visible after the next beat starts?" If yes, it needs `>=` + fade-in-only.

34. **Deterministic animation timing — use `endSec` not `performance.now()`** — When computing animation values (glow pulses, oscillations, rotations) inside ending/cinematic sequences, use `endSec` (relative to sequence start) instead of `performance.now()` (absolute wall clock). Absolute timing makes animation phase depend on when the sequence started, breaking reproducibility and making it impossible to match phase across runs. Pattern: `Math.sin(endSec / 0.4)` (deterministic, resets with ending) vs `Math.sin(performance.now() / 400)` (drifts per session). This also applies to any `Date.now()` usage — both are absolute and both break determinism.

35. **Glow pulse must floor at base intensity** — When adding oscillatory pulse to a glow/brightness value, the pulse can go negative and dim below the intended baseline. FIX: `Math.max(baseGlow, baseGlow + pulse)` ensures the pulse only adds brightness on the positive half-cycle, never subtracts. WRONG: `Math.max(0, baseGlow + pulse)` floors at 0, so a `-0.15` pulse against a `0.7` base produces `0.55` — visibly dimmer than intended. CORRECT: floor at the base so pulse is purely additive.

36. **Delegation timing — delegate early, not late** — User correction: "why arnt you deligating you will run out of context." When the orchestrator self-executes patches (e.g., finishing a slice that the executor partially completed), it consumes context tokens that could have been used for subsequent phases. RULE: if a task involves 5+ patches to a large file, delegate the entire batch to an executor-agent rather than doing 2-3 patches yourself and hoping to delegate the rest. Self-execution should only happen when the remaining work is genuinely small (<3 patches) or when all delegation paths have been exhausted. PATTERN: Phase 1 executor hit max_iterations after completing 3 of 5 slices — instead of immediately delegating the remaining 2, the orchestrator self-executed them, consuming context. Better approach: recognize the partial completion early and immediately delegate a smaller focused slice ("complete remaining S9 and S10") rather than doing the work yourself first.

37. **Duplicate const declarations in constant refactoring** — When the executor creates new `const` declarations (renaming, consolidating, or moving constants), it commonly does NOT check if the target name already exists elsewhere in the file. Result: duplicate `const` declarations causing JS `SyntaxError: Identifier already declared`. Example: plan said "create `const DASH_CHARGE_MAX = 180`" in a new frame-count section — but `DASH_CHARGE_MAX` already existed in an earlier dash constants section. FIX: before adding any `const` declaration, run `grep -n '^const TARGET_NAME\|let TARGET_NAME'` to find ALL existing definitions. If found, use the existing declaration and skip the new one. PATTERN: this applies to any refactoring that renames, moves, or creates constants — always audit for existing definitions first.

38. **Secondary reference docs have stale cross-references** — When updating documentation for a change, the plan typically names primary docs (ROADMAP.md, Project-Constraints.md) but misses secondary reference docs (Project-Reference.md, File-Structure-Reference.md, Visual-Story-Design.md) that also reference the changed concepts. These secondary docs can have 20+ stale references. FIX: the documentation audit must grep ALL `.md` files, not just the ones in the plan: `grep -rn 'SEARCH_TERM' --include='*.md' .` after executing changes. The reviewer-agent commonly catches this as a Medium-severity finding — but proactive prevention is better. Include `grep -rn` of all removed constant/function names across all `.md` files as a final validation step in every RIPER close process.
39. **False-positive collision checks from physics drift** — When adding collision/death checks to an axis that is NOT the primary movement direction, micro-drift from gravity or floating-point position changes can trigger false positives. SESSION EXAMPLE: A Y-axis MAGICAL_WALL death check inside the Y-collision `else` branch (no collision detected) killed the player during ANY horizontal dash through MAGICAL_WALL, because gravity added `vy=0.07` per tick, making `prevY !== P.y` true even without a real Y collision. The player's center was legitimately inside MAGICAL_WALL (they were passing through horizontally), so the check killed them. FIX: (a) use position-based guards (`prevY !== P.y`) but test with frame-by-frame traces to verify they don't fire from drift, (b) prefer removing redundant axis checks when other checks (X-axis collision + timer expiry + persistent safety net) already cover the stuck scenario, (c) NEVER rely on `prevY !== P.y` as a "collision happened" indicator — it only means "position changed," which gravity alone satisfies. REVIEWER CHECK: for every new collision/death check, trace through a scenario where the player moves ONLY in the orthogonal direction with gravity active.
40. **`browser_console` TDZ with repeated `const`/`let` declarations** — Each `browser_console` call reuses the same execution context. `const` or `let` declarations from a previous call remain and cause "Identifier already declared" errors on subsequent calls. WORKAROUND: wrap multi-statement console code in an IIFE: `(function(){ ... return result; })()`. This avoids TDZ from previous turns. ALTERNATIVE: use `var` (function-scoped, not block-scoped) or avoid named variables entirely by chaining expressions. PATTERN: this error appears as `SyntaxError: Identifier 'x' has already been declared` and is NOT a codebase bug — it's a browser_console session artifact.
41. **JS syntax validation for single-file HTML games** — `node --check` on golem.html fails because HTML contains CSS, text nodes, and title content that node treats as JS. CORRECT extraction: use Python regex to extract only `<script>` block content: `scripts = re.findall(r'<script(?:\s[^>]*)?>\s*([\s\S]*?)\s*</script>', html); open('/tmp/check.js','w').write('\n'.join(scripts))`. Then `node --check /tmp/check.js`. DO NOT strip tags with `re.sub(r'<[^>]+>', '', html)` — this leaves CSS and text content in the JS stream and produces misleading syntax errors about non-JS content.
42. **Frame-by-frame physics tracing in browser_console** — When debugging collision or movement issues, use IIFE-wrapped update loops that log state each frame: `(function(){ let r=[]; for(let i=0;i<20;i++){ r.push('F'+i+':x='+Math.round(P.x*10)/10+' tile='+_getTile(cx,cy)+' dash='+P.dashing); update(); if(animState!=='idle'){r.push('DIED:F'+(i+1)); break;} } return r.join('|'); })()`. This produces a single pipe-delimited string showing exactly which frame the state changed. CRITICAL: the game uses a fixed-timestep accumulator (`simAcc`) — calling `update()` without advancing `simAcc` may skip physics entirely if `simAcc < SIM_DT`. Either set `simAcc=0` and call `update()` (one tick), or accumulate `simAcc += 1000/SIM_HZ` before each `update()` call.

## Session Reference

- `references/browser-physics-verification.md` — frame-by-frame physics testing, collision function probing, and separate-axis collision debugging patterns
- `references/static-physics-analysis.md` — source-code tracing of physics bugs when browser vision unavailable (off-by-one, boundary conditions, collision cycles)
- `references/browser-post-refactor-verification.md` — verify single-file game structural integrity after refactoring (function counts, game state, JS syntax)
- `references/executor-timeout-prevention.md` — prevent and recover from executor-agent 600s timeouts on large file rewrites
- references/html-embedded-js-refactoring-verification.md — verify JS syntax, old pattern elimination, and new pattern presence for single-file HTML apps after multi-slice refactoring
- references/single-file-html-js-syntax-validation.md — extract and validate embedded JS syntax in single-file HTML apps using node --check
- `references/game-loop-state-debugging.md` — audit all callers when modifying shared game loop state variables (screenFade, gameState, transitioning)
- `references/hi-dpi-canvas-rendering.md` — coordinated Hi-DPI canvas rendering pattern (backing store, layout size, context transform)
- `references/chamber-diff-parsing-patterns.md` — (NOTE: file does not exist; parsing requirements are documented inline in Common Pitfalls #10-12 above)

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
This guardrail applies to any future Kit hygiene work.