# RIPER Pitfalls: HTML Canvas, Single-File JS Games & Interactive Animation

**Extracted during kit hygiene (2026-06-08).**

These pitfalls were harvested from extensive use of the `riper-orchestrator` (and its sub-agents) while building and refactoring a complex **single-file HTML application** that combines:

- Canvas 2D rendering (glyphs, particles, HUD, cinematic sequences)
- Fixed-timestep physics / entity system (gravity, collisions, stacking, riders, one-way platforms)
- Grid-based level data with custom tile constants (SOLID, EMPTY, SPECIAL)
- Phase / sequence state machines for narrative, endings, and UI flows
- Hi-DPI scaling, viewport fitting, rAF lifecycle, CSS transforms on wrappers
- RTL text (Hebrew), caption pacing, glow/animation timing, input edge detection

They are **highly unlikely** to appear in typical use of the orchestrator for:
- Backend, API, or CLI work
- Multi-file component-based web apps (React, etc.)
- Data pipelines, ML, or non-visual automation
- Standard library or server-side refactoring

**Purpose of extraction:** Keep the main `riper-orchestrator/SKILL.md` focused on universal process, delegation, handoff, and quality patterns. Domain knowledge stays here so it can be selectively included in context when relevant.

When working on canvas/game/interactive projects, explicitly pass excerpts or the whole of this file (plus the sibling technique docs) to the research/planner/executor/reviewer agents.

## Related Technique References (in this directory)

Load these for deeper patterns and verification scripts:

- `game-loop-state-debugging.md` — grep caller audit for shared state vars (e.g. animationState, appState)
- `hi-dpi-canvas-rendering.md` — the exact 3 coordinated changes + sentinel + DPR vs integer snap tradeoffs
- `browser-physics-verification.md` + `static-physics-analysis.md` — frame-by-frame tracing, separate-axis collision, off-by-one diagnosis
- `single-file-html-js-syntax-validation.md` + `html-embedded-js-refactoring-verification.md` + `browser-post-refactor-verification.md` — syntax extraction, old/new pattern verification, post-edit integrity
- `chamber-diff-parsing-patterns.md` — the static analysis tool `--strict` regex expectations and grid parser quirks (orig #10-12)
- `executor-timeout-prevention.md` — splitting large canvas refactors
- `magical-wall-debugging.md`, `one-way-platform-and-entity-landing.md` — entity-specific collision edge cases
- `process-audit-2026-05-16.md` — historical process notes

## Grid, Level Data & Static Analysis

**Static analysis tool parsing patterns (orig #10)**

When implementing grid-based data, the static analysis tool `--strict` uses regex patterns that require specific code formatting. The executor often writes idiomatic code that the parser cannot match. Required formatting: (a) column fills must use literal numbers — `grid[y][24]=SOLID` works, `grid[y][w-1]=SOLID` does NOT match the pattern, (b) multi-statement loops need braces, (c) loop bounds must be literal digits, not expressions. Without matching these patterns, --strict reports false mismatches even when the data is correct.

**Static analysis tool parser bug: numeric column literals (orig #11)**

The multi-loop handler only recognized certain column expressions, NOT numeric literals like `24`. FIX: add `int(col_expr)` fallback so `grid[y][24]` is parsed. If --strict shows mismatches on boundaries despite correct code, check whether the parser is skipping literal column entries.

**Validation warnings vs implementation errors (orig #12)**

The static analysis tool `--strict` reports design-level warnings (spawn has no floor below, pit has EMPTY neighbor) as ERRORs. These are structural notes about the grid design, NOT placement errors. "0 tile mismatches" means the implementation is correct — the warnings are about the level design itself. When the user says "implement exactly as defined, do not question design choices," treat these warnings as informational only.

**IIFE construction order: EMPTY overrides must precede tile placement (orig #13)**

In the multi-step convention, boundary walls set SOLID everywhere. EMPTY override loops clear floor areas. Special tiles (SPECIAL_TILE_TYPE) then place on top. If EMPTY runs AFTER tile placement, it wipes out those tiles. The fix: put EMPTY override loops BEFORE special tile assignments. Verify with the static analysis tool `--strict` — missing tiles show as "expected X, got EMPTY". Example bug: a row had special tiles placed before the EMPTY loop, so the loop overwrote them, leaving the row with only boundary walls — the special tile pattern was invisible until inspection revealed the row was empty where tiles should be.

**Grid-construction verification before applying code (orig #15)**

Before patching a single-file HTML app with new grid code, simulate the grid construction in Python to verify it matches the target design. Use the same tile constants and step ordering as the code would use. This catches off-by-one errors, missing overrides, and incorrect step ordering. Example: caught two bugs via Python simulation — (a) boundary loop used wrong bounds (missing one tile), (b) a row had no EMPTY override so boundary loop left entire row as SOLID instead of open floor. Both bugs would have been invisible in a visual test but caused real issues. Run the static analysis tool `--strict` AFTER applying the fix to confirm 0 mismatches, but use simulation BEFORE applying to catch errors early.

## Entity Systems, Physics & Collision

**Single-entity to array-iteration conversion: audit return/continue (orig #14)**

When converting single-entity patterns to array iteration, `return` statements in the original code exit the entire function, not just skip one entity. After wrapping logic in a for-loop, change `return` to `continue` where the intent is "skip this entity and check the next." Example: `resolveEntityCollision` had `if(isOnTop) return` which correctly skipped a single entity but would incorrectly exit the loop entirely when multiple entities exist — the fix requires `if(isOnTop) continue`. Audit ALL control flow statements (return, break, early-exit guards) when converting to loops.

**Recursive propagation in stacked/chained entities (orig #16)**

When entities can stack or chain (blocks on blocks, riders on supports), a single-level propagation function only affects direct neighbors. Effects must propagate recursively to reach entities 2+ levels deep. Pattern: after applying displacement/effect to a dependent entity, recursively call the propagation function on that entity with the same parameters. Example: `propagateToRiders(entity, dx)` only moved entities directly on the top surface — entities on top of those riders stayed stationary. Fix: add `propagateToRiders(other, dx)` after `other.x += dx` so the displacement cascades up the stack. Safety: existing guards (`if(!dx) return`, self-skip, acyclic direction) prevent infinite recursion. Max depth bounded by entity array length. ALWAYS audit: can entities in this system form chains or stacks deeper than 2? If yes, propagation must be recursive.

**Gate visual effects, not physics — for oscillation/spam bugs (orig #19)**

When a visual effect (particles, sounds, screen shake) spams due to physics oscillation (gravity micro-fall, sub-pixel jitter), DO NOT fix the underlying physics unless the physics itself is wrong. Instead, gate the visual effect so it only fires on genuine state transitions. Pattern: compare previous-position to current threshold with strict inequality. Example: landing particles spawned every frame because gravity oscillation kept velocity true. Fix was `const justLanded = prevY + entityHeight < surfaceY` (strict, not `<=`) — only spawn when feet were actually above the surface, not when already resting. This avoids touching collision, snap tolerance, ground state, coyote time, ability charge, eligibility — all of which depend on the existing physics behavior. The oscillation can remain invisible; the symptom is cosmetic only.

**False-positive collision checks from physics drift (orig #39)**

When adding collision/death checks to an axis that is NOT the primary movement direction, micro-drift from gravity or floating-point position changes can trigger false positives. SESSION EXAMPLE: A Y-axis collision/death check inside the Y-collision `else` branch (no collision detected) killed the entity during ANY horizontal movement through a pass-through element, because gravity added `entityVelocityY=0.07` per tick, making `prevY !== entity.y` true even without a real Y collision. The entity's center was legitimately inside the pass-through element (moving horizontally), so the check killed it. FIX: (a) use position-based guards (`prevY !== entity.y`) but test with frame-by-frame traces to verify they don't fire from drift, (b) prefer removing redundant axis checks when other checks (X-axis collision + timer expiry + persistent safety net) already cover the stuck scenario, (c) NEVER rely on `prevY !== entity.y` as a "collision happened" indicator — it only means "position changed," which gravity alone satisfies. REVIEWER CHECK: for every new collision/death check, trace through a scenario where the entity moves ONLY in the orthogonal direction with gravity active.

## Rendering, Phases & Visual State

**Cascade-rendering overlap in conditional blocks (orig #17)**

When rendering uses cascading `if(phase >= N)` guards, ALL earlier blocks also execute when `phase >= N+1`. Text or UI elements at the same screen position in different phase blocks will OVERLAP. Example: phase 3 message overlapped with phase 4 text at the same coordinate because both conditions were true. Fix: add upper-bound guards (`phase >= 3 && phase < 4`) or ensure each phase's elements use distinct positions. ALWAYS check: when phase N adds text/UI, do any earlier phases also render at that same coordinate?

**Hebrew RTL text on Canvas 2D (orig #18)**

Canvas `fillText()` does not automatically handle RTL scripts. Hebrew text rendered without `ctx.direction = 'rtl'` will display LTR (reversed letter order). For אמת (EMET), this renders as Tav-Mem-Aleph visually instead of the correct Aleph-Mem-Tav. Fix: set `X.direction = 'rtl'` before every `fillText()` call that renders Hebrew (or other RTL) text. Apply this to: glyph tile rendering, HUD displays, orbit animations, and ending sequences. Note: mixed LTR/RTL strings (e.g., `"Name: א ○"`) depend on browser Bidi algorithm — generally works in Chrome/Edge but may differ in Firefox/Safari.

**CRITICAL: `X.direction` is a persistent context property.** Once set to `'rtl'` for Hebrew, ALL subsequent `fillText()` calls render backwards — including English text — until explicitly reset. English messages after Hebrew rendering will show reversed punctuation (periods at start, text truncated at end). Fix: set `X.direction = 'ltr'` before every English `fillText()` call that follows any RTL rendering in the same frame. Common miss: the message overlay render block had no direction reset after the Hebrew HUD rendered RTL earlier in the same render function, causing "Clay reforms..." to display as "...Clay reform". Audit pattern: grep for `X.direction` — every RTL set needs a matching LTR reset on the next English text path.

**Render guard overreach on state flags (orig #21)**

When adding state guards to render functions, the executor commonly over-includes states. Example bug: `if(appState==='title' || appState==='paused') { hudBar.style.display='none'; }` hid the HUD during pause because `togglePause()` never restores it — HUD only returned via `startGame()` or page refresh. FIX: each guard must match its OWN state only (`if(appState==='title')`). REVIEWER CHECK: for every `style.display='none'` guard, verify that a corresponding `style.display='flex'` (or original value) exists in ALL exit paths from that state, not just one. If state A sets `display:none`, every transition FROM state A must restore it — otherwise the UI element is permanently hidden until a different state that happens to restore it.

**CSS-only changes still need full RIPER when requested (orig #24)**

Even when the change is purely CSS (responsive scaling, theming, layout), the user-triggered "full riper" phrase requires all four agents. Research is still valuable (examines existing CSS rules, HTML structure, overlay positioning, existing constraints). Execution is typically `patch()` calls — fast and safe. Review catches over-engineering: unnecessary `calc()` for non-existent borders, redundant `object-fit` on `<canvas>` (already handled by `width:100%; height:auto`), or missing scaling on sibling elements (HUD bar, wrapper container). Pattern: the spec often gives a minimal rule (`canvas { max-width: 100vw }`) but the actual implementation needs the full container hierarchy (`#app-wrapper`, `#hud-bar`, `#app-shell`, `canvas`) to scale together. Always research the complete element tree, not just the target selector. For Hi-DPI canvas rendering, see pitfall below and `references/hi-dpi-canvas-rendering.md`.

**`transform: scale()` requires unitless values — viewport `calc()` returns `none` (orig #25)**

CSS `transform: scale(min(calc(100vw / 800), calc(100vh / 512)))` does NOT work in any browser. `scale()` requires unitless numbers, but `calc(100vw / 800)` produces a CSS `<length>`, not a `<number>`. The browser silently rejects it and returns `none` (identity transform). WORKAROUND: use JS to compute the scale factor and set `element.style.transform = 'scale(' + factor + ')'` — `window.innerWidth / 800` produces a unitless JS number. Also consider: the spec's CSS-only approach (e.g., `max-width: 100vw` on canvas) may only scale one element, missing siblings (HUD bar, overlays). A JS `transform: scale()` on a wrapper parent scales everything uniformly. VERIFICATION: test `transform: scale(calc(100vw / 800))` in browser console via `getComputedStyle()` — if it returns `"none"`, the browser does not support it and JS fallback is required.

**Hi-DPI canvas rendering requires 3 coordinated changes (orig #26)**

To render a canvas at 2x internal resolution for crisp pixels, three things must change together: (a) backing store: `C.width = W * s; C.height = H * s;`, (b) layout size: `C.style.width = W + 'px'; C.style.height = H + 'px';` (keeps CSS box at original dimensions), (c) context transform: `X.setTransform(s, 0, 0, s, 0, 0);` inside the render function. MISSING ANY ONE causes visual artifacts. COORDINATION with wrapper scaling: wrapper handles viewport fit, Hi-DPI handles rendering sharpness — they are INDEPENDENT. For screen-filling games (no letterboxing), use `s = Math.min(2, Math.max(1, window.devicePixelRatio || 1))` for internal scale and keep wrapper on fractional scaling. Integer viewport snap (`Math.floor(Math.min(innerWidth/W, innerHeight/H))`) creates letterboxing — the game does NOT fill the screen. CRITICAL: setting `C.width` / `C.height` clears canvas AND wipes ALL context state — re-apply `setTransform` each frame. Sentinel initialization: use `var _dpiScale = 0` (not `1`) so the first `applyScale()` call always runs — if initialized to the expected first value, the early-return guard skips setup entirely.

See the full pattern and trade-offs in `references/hi-dpi-canvas-rendering.md`.

**Exclusive phase rendering creates choppy transitions (orig #32)**

When converting cascading `if(sequenceState >= N)` to exclusive `if(sequenceState === N)` to fix caption overlap (see pitfall above), visual elements that should persist across phases (background, sprite, persistent stats) may disappear. Pattern: phases 1-4 use `===` for exclusive caption/glyph rendering, but phases 5-6 use `>=` so stats and buttons persist. Always audit: does each phase's visual element need to persist to later phases, or is it truly phase-scoped? For smooth cinematic sequences, consider overlap windows (e.g., render phase N captions during phase N+1 with fading alpha) instead of hard exclusivity.

**Persistent captions need `>=` guard + fade-in-only (orig #33)**

When narrative text should persist through the end of a sequence (not fade out), use `sequenceState >= N` (not `=== N`) AND a fade-in-only alpha: `Math.min((sequenceTime - start) / fade_duration, 1)`. The `displayAlphaSec()` helper fades in AND out — it will cut off text that extends past the next phase boundary. Example bug: a line started at 12.5s with `sequenceState === 4`, so it was cut off at 14.0s when phase 5 began — it never completed its display cycle. FIX: change guard to `>=` and replace `displayAlphaSec()` with simple fade-in clamp. REVIEWER CHECK: for each caption, ask "should this text remain visible after the next phase starts?" If yes, it needs `>=` + fade-in-only.

## Timing, Animation, Narrative & UX

**Narrative text pacing — reviewer validates math, not readability (orig #29)**

When implementing caption/fade timing for narrative text in games or canvas apps, the reviewer-agent will verify that fadeIn/hold/fadeOut values are mathematically consistent and non-conflicting, but will NOT flag that 60-frame hold (1 second) is unreadable for multi-word sentences. USER CORRECTION: "messages fade in and out FAAR too quickly, humans can't read it, slow it down A TON, player needs 3 seconds for each one at LEAST." RULE OF THUMB: minimum 180 frames (3 seconds) hold time at full opacity for any narrative caption longer than a few words. Use a dedicated displayAlpha helper with configurable timing: `displayAlpha(frame, start, fadeIn, hold, fadeOut)` — decouples caption visibility from visual phase state. Stagger multiple lines (offset start frames) so they hand off smoothly rather than appearing simultaneously. Always include the hold duration in review context so the reviewer can flag unrealistic reading times.

**Frame-count constant scaling formula — proportional, not absolute (orig #30)**

When converting frame-based timing to a fixed-timestep system with configurable Hz, the formula for derived constants must preserve real-world duration. WRONG: `Math.ceil(3 * simHz)` (produces 720 ticks at 240 Hz — 3 seconds of ticks, not the original 180 frames at 240 Hz which was 0.75 seconds). WRONG: `Math.ceil(3 * simHz / 60)` (produces 12 ticks — 50ms, far too fast). CORRECT: `Math.ceil(base_value * (simHz / BASE_HZ))` — e.g., `Math.ceil(180 * (simHz / 240))`. At 240 Hz: 180 ticks (0.75s, original). At 144 Hz: 108 ticks (0.75s, same real-world duration). The ratio `simHz / BASE_HZ` scales proportionally. Always verify: the real-world duration in milliseconds must be identical across modes. Formula: `real_ms = (base_value / BASE_HZ) * 1000`. If you convert to seconds first (`3 * simHz`), you're computing "seconds worth of ticks at the new rate" which is 40× the original intent when BASE_HZ=240.

**TDZ (Temporal Dead Zone) with const-derived variables (orig #31)**

When derived `let` variables are initialized from `const` base constants declared later in the file, JS throws "can't access lexical declaration before initialization." Example: `let ANIM_TOTAL_ACTUAL = ANIM_TOTAL_FRAMES;` at line 129, but `const ANIM_TOTAL_FRAMES = 90;` at line 606. FIX: inline the default values directly (`let ANIM_TOTAL_ACTUAL = 90;`) or reorder declarations so base constants precede derived variables. The executor commonly copies the base constant name into the derived initializer without checking declaration order — always verify with `grep -n 'const ANIM_TOTAL_FRAMES'` before applying. This is a runtime crash, not a syntax error — `node --check` passes but the browser throws on load.

**Deterministic animation timing — use `sequenceTime` not `performance.now()` (orig #34)**

When computing animation values (glow pulses, oscillations, rotations) inside ending/cinematic sequences, use `sequenceTime` (relative to sequence start) instead of `performance.now()` (absolute wall clock). Absolute timing makes animation phase depend on when the sequence started, breaking reproducibility and making it impossible to match phase across runs. Pattern: `Math.sin(sequenceTime / 0.4)` (deterministic, resets with ending) vs `Math.sin(performance.now() / 400)` (drifts per session). This also applies to any `Date.now()` usage — both are absolute and both break determinism.

**Glow pulse must floor at base intensity (orig #35)**

When adding oscillatory pulse to a glow/brightness value, the pulse can go negative and dim below the intended baseline. FIX: `Math.max(baseGlow, baseGlow + pulse)` ensures the pulse only adds brightness on the positive half-cycle, never subtracts. WRONG: `Math.max(0, baseGlow + pulse)` floors at 0, so a `-0.15` pulse against a `0.7` base produces `0.55` — visibly dimmer than intended. CORRECT: floor at the base so pulse is purely additive.

**Reviewer context must include user-facing requirements (orig #28)**

When delegating to reviewer-agent, the goal/context MUST explicitly state visual/UX constraints like "game must fill the screen," "no letterboxing," or "must preserve existing scroll behavior." The reviewer approves technically correct code that violates unstated UX goals. Example: reviewer approved integer-snap scaling that letterboxed because "must fill screen" was only in user expectations, not in the review context. FIX: include a "User-facing requirements" section in review delegation context.

## Game Loop, rAF, Reset & Input

**rAF lifecycle mismatch in reset/start pairs (orig #22)**

When a `resetState()` function cancels `requestAnimationFrame` (`cancelAnimationFrame(id)`), the function that starts an application MUST re-schedule the loop. The executor typically writes the reset function correctly but forgets that `startGame()` needs `animationFrameId = requestAnimationFrame(loop)`. SYMPTOM: screen freezes on the last rendered frame after pause -> menu -> start again — no console errors, no visible crash, just a static image. FIX: add `animationFrameId = requestAnimationFrame(loop)` to `startGame()`. OPTIONAL OPTIMIZATION: guard the loop function so it only reschedules during active states (`if(appState==='playing'||appState==='paused') animationFrameId = requestAnimationFrame(loop)`) — this prevents the loop from running behind a title screen overlay. REVIEWER CHECK: whenever resetState cancels rAF, grep for all callers of startGame() and verify each one re-schedules the loop.

**Redundant double-reset in chained calls (orig #23)**

When one function calls another that also resets state (e.g., restart calls `resetState()` then `returnToMenu()`, which also calls `resetState()`), the double call is safe (operations are idempotent) but wasteful. Prefer having the inner function own the reset responsibility and letting callers just invoke it once.

**`browser_press` may not produce correct `e.code` values (orig #27)**

When testing keyboard-dependent features (pause toggle, ability activation), `browser_press({key: 'x'})` may dispatch `'KeyX'` or just `'x'` depending on browser/shift state. The app uses `e.code` (e.g., `'KeyX'`) not `e.key`. If browser keyboard testing fails, use `browser_console` to directly call the JS function (e.g., `togglePause()`) or manually set `keys['KeyX'] = true` and force a fresh edge detection cycle.

## Large Content, Inlining & Debugging

**Executor SVG corruption on large inline content (orig #20)**

When the executor-agent inlines large SVG files (multi-kilobyte path data), it can produce massive data duplication — repeating path segments hundreds of times (e.g., `.037-1.196-.074-2.392` repeated 20+ times), inflating the SVG from ~7KB to ~9KB. The output passes JS syntax checks but renders as visual artifacts. ALWAYS verify inlined SVG by: (a) comparing path count and character length against the source file, (b) grep-checking for repetition patterns like `grep -c 'repeated-segment'`, (c) comparing the inlined SVG block character count to the original file size. Pattern: original source.svg was 6769 bytes; corrupted version was 9050 chars with 2200 bytes of duplicated garbage.

**Frame-by-frame physics tracing in browser_console (orig #42)**

When debugging collision or movement issues, use IIFE-wrapped update loops that log state each frame: `(function(){ let r=[]; for(let i=0;i<20;i++){ r.push('F'+i+':x='+Math.round(entity.x*10)/10+' tile='+getTileAt(cx,cy)+' dash='+entity.dashing); update(); if(animationState!=='idle'){r.push('DIED:F'+(i+1)); break;} } return r.join('|'); })()`. This produces a single pipe-delimited string showing exactly which frame the state changed. CRITICAL: the app uses a fixed-timestep accumulator — calling `update()` without advancing the accumulator may skip physics entirely if `accumulator < TICK_DT`. Either set `accumulator=0` and call `update()` (one tick), or accumulate `accumulator += 1000/TICK_HZ` before each `update()` call.

**Executor misses shared-state edge cases (orig #9 — game-specific examples)**

When modifying a shared application state variable (animationState, transitionFlag, appState), the executor typically only checks the callers in the immediate scope. The reviewer-agent is REQUIRED to catch callers outside that scope (e.g., a transition function also set `animationState=1` but wasn't in the executor's task). NEVER skip the review phase for loop or shared state changes — this is the single highest-yield review target. See `references/game-loop-state-debugging.md` for the grep-based caller-audit technique.

(Generalized version lives in the core SKILL.md Common Pitfalls.)

## Meta / Hygiene Notes (Canvas Context)

Some of the meta pitfalls (#43, #44 in original SKILL) about patch hygiene, cross-reference survival, and grep-after-rename were discovered while cleaning this very document and its references during game-related refactors. They are now covered in the core "Kit cleanup" and "Cross-reference audit" pitfalls in SKILL.md, but the concrete triggers (26 patches to this SKILL.md leaving residual `gameState` / `chamber_diff` terms and broken `shared-state-debugging.md` link) are preserved here as a reminder of how domain-specific terminology leaks into orchestrator docs.

---

**End of domain-specific pitfalls.** Return to `riper-orchestrator/SKILL.md` for the general process guardrails and the mandatory close process (documentation-maintainer + roadmap-updater).
