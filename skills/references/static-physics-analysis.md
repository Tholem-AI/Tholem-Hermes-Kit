# Static Physics Analysis for Single-File HTML Applications

When browser vision/headless tools are unavailable (e.g., model returns 500 on image input), analyze application physics bugs by reading the source code and tracing frame-by-frame logic on paper. This is often faster than runtime probing for collision bugs.

## Technique

### 1. Identify the Collision Loop

Find the Y-movement block. Look for:
- `entity.y += entity.vy` followed by grid-space iteration
- `Math.floor((entity.y + entity.height - 1) / T)` — the tile row calculation
- The collision function called: `collidesX()`, `collidesNoPlatform()`, or `collidesAbility()`

### 2. Trace the Bug Case

Calculate what happens at the exact boundary condition:
- Entity snapped to platform top: `entity.y = gy * T - entity.height`
- Feet bottom: `entity.y + entity.height = gy * T` (exactly on tile boundary)
- gy2 calc: `Math.floor((gy*T - 1) / T) = gy - 1` — **platform row excluded**
- Collision loop `for(gy=gy1; gy<=gy2; gy++)` never reaches the platform tile

### 3. Identify the Feedback Loop

Most physics bugs are cycles, not one-off failures:
1. Land → `onGround = true`
2. Next frame: collision misses (off-by-one) → `onGround = false`
3. Gravity resumes → player falls through
4. Next frame: too far to re-detect (one-way guard fails) → permanent fall-through

### 4. Check All Call Sites

After finding the fix location, verify it doesn't affect related paths:
- X collision block (should remain conservative with `-1`)
- Ability collision (may use different function)
- Push block collision (uses `tileCollides` → `isSolid()` only, no platforms)
- Entity AABB collision (separate from tile grid)

## Common Static Patterns

| Pattern | File location | What to check |
|---------|--------------|---------------|
| Off-by-one in gy2 | Y collision block | `(entity.y + entity.height - 1)` vs `(entity.y + entity.height)` |
| One-way too strict | `isPlatformSolid()` | `prevFeet <= gy * T` vs `<= gy * T + tolerance` |
| Landing only on vy>0 | Y resolve branch | `land()` only in `vy>0` path; standing (vy=0) preserves `onGround` |
| X collision includes platforms | X collision block | Should use `collidesNoPlatform`, not `collidesX` |
| Gravity coupling | Gravity section | Only applies when `!entity.onGround` |
| AABB collision over gaps | Push block Y check | Full AABB detects adjacent support — block never falls over 1-tile gap |
| X snap-back oscillation | Push block X check | X collision snaps block back over gap before Y can drop it far enough |

### AABB Over 1-Tile Gaps (push blocks, same-size entities)

Full AABB collision sees solid tiles on BOTH sides of a 1-tile gap when the entity straddles the edge. The entity never falls because support is always detected somewhere within the AABB.

**Static check:** Look for `tileCollides(ch, PB.x, PB.y, PB.w, PB.h)` in Y gravity section. If it checks all tile columns overlapping the entity, it will always detect adjacent floor tiles as support.

**Fix pattern:** Center-column support check (`cx = Math.floor((x+w/2)/T)`) + conditional X skip when center column has no support. See `html5-game-physics-debugging` skill for full implementation.

### X Snap-Back Oscillation (gap crossing)

Even with correct Y gap detection, X wall collision can snap the entity back BEFORE gravity pulls it below the floor level. At slow push speeds (1.25 px/frame) + weak gravity (0.3 px/frame²), the entity moves horizontally faster than it falls vertically.

**Static check:** X collision runs before Y movement in the same frame. If X collision detects an adjacent solid tile, it snaps the entity back — undoing the gap entry.

**Fix pattern:** Detect gap BEFORE X movement. Skip X wall collision when center column is over gap. Apply gravity boost (4x) to ensure entity falls far enough before X collision could snap it back.

**Debug trace (console):**
```javascript
// Instrument overGap detection
for(var i=0; i<30; i++) {
  var bcx = Math.floor((PB.x+PB.w/2)/T);
  var bcy = Math.floor((PB.y+PB.h)/T);
  var overGap = !isSolid(getTile(ch, bcx, bcy));
  updatePushBlock();
  console.log('F'+i+': PB('+PB.x.toFixed(1)+','+PB.y.toFixed(1)+') cx='+bcx+' gap='+overGap);
}
```

## When to Use

- Browser vision tools unavailable (model limitation)
- Bug is deterministic and reproducible in code (off-by-one, boundary conditions)
- Fix is a small surgical edit (not a systemic redesign)
- Combined with research-agent for evidence, executor-agent for patch
- Combined with research-agent for evidence, executor-agent for patch
## See Also
- `../riper-orchestrator/references/browser-physics-verification.md` — runtime frame-by-frame testing when browser IS available
- `../riper-orchestrator/references/one-way-platform-and-entity-landing.md` — detailed platform/entity collision patterns
- `html5-game-physics-debugging` skill — runtime debugging with browser console
