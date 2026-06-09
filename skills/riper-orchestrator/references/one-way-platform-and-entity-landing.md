# One-Way Platform & Entity AABB Landing Collision Patterns

Session: 2026-05-17, SOURCE_FILE.html collision bug fixes. Condensed from research, planning, execution, and review phases.

## Pattern 1: One-Way Platform "Side Entry + Snap to Top"

### Symptom
Player walks or dashes horizontally into the side of a one-way platform tile and gets snapped to the top of the tile row — without an intentional jump or fall.

### Root Cause Chain
1. **X-axis collision skips platforms** — `collidesNoPlatform()` checks only `isSolid()` tiles. One-way platforms are intentionally excluded so the entity can fall through from above.
2. **Entity enters the platform's grid cell** — because X collision ignores the platform tile, the entity's AABB overlaps the platform's tile row.
3. **Y-axis collision runs with `isPlatformSolid()`** — the check `prevY <= curY` (whole-body didn't move up) is **always true** under gravity (0.07 px/frame). The entity is barely moving down, which satisfies the condition.
4. **Snap resolution fires** — `entity.y = gy2 * T - entity.height` places entity feet at the top of the platform tile row.

### Fix
Replace the weak `prevY <= curY` check with a **feet-above-platform-surface** test:

```js
// BEFORE: always true under gravity (prevY <= curY simplification)
return prevY + entity.height <= curY + entity.height;

// AFTER: feet must have been above the platform tile top at frame start
const platTop = gy * T;
return prevY + entity.height <= platTop;
```

Requires passing the tile's grid coordinates (`gx, gy`) to `isPlatformSolid()`.

### Key Insight
The `prevY <= curY` check was intended to mean "entity was above the platform" but actually means "entity didn't move up this frame." Gravity always satisfies the latter. The correct test compares entity feet position against the platform tile's actual surface height (`gy * T`), not against the entity's own previous Y.

## Pattern 2: Entity AABB Landing Without Actual Fall

### Symptom
Player walks past or stands next to a pushable block (or other AABB entity) and gets snapped on top of it — without falling onto it.

### Root Cause Chain
1. **Entity collision is separate from tile collision** — push blocks use AABB checks (`intersects()`) independent of the tile grid system.
2. **Landing condition too permissive** — `entity.vy >= 0` allows vy=0 (standing still, walking past). The `+4px` tolerance band means feet within 4px above the entity triggers "landing."
3. **X resolution places entity adjacent** — when `resolveEntityCollision()` separates the entity from the block on the X axis, the entity ends up just next to it.
4. **Next frame Y check fires** — AABB detects overlap (entity feet are within the 4px tolerance), vy >= 0 is satisfied, snap resolution places entity on top.

### Fix
Three changes:

```js
// BEFORE
if(intersects(...) && entity.vy >= 0) {
    if(prevY + entity.height <= block.y + 4) { snap to top }
}

// AFTER
if(intersects(...) && entity.vy > 0 && Math.abs(entity.vx) < 3) {
    if(prevY + entity.height <= block.y + 2) { snap to top }
}
```

- `vy > 0` (strict) — requires actual downward velocity, not just standing
- `Math.abs(entity.vx) < 3` — prevents landing during fast horizontal approach (dash 10px/frame). Threshold of 3 is above walk terminal velocity (2.5) so normal walking-onto-block still works.
- `+2` tolerance (was `+4`) — tight enough to prevent side-entry snapping, wide enough for terminal velocity (2.5px/frame)

### Key Insight
The `vy >= 0` condition was the primary enabler — it meant standing still against a block's side qualified as "landing." The tolerance band (`+N` pixels) determines how far above the entity the feet can be and still count as a landing. At terminal velocity (2.5px/frame), feet were ~2.5px above at frame start, so tolerance must be >= 2.5 for legitimate landings but < the distance a side-walking player's feet are from the entity top. A horizontal-velocity guard (vx < threshold) provides an additional safety net for dash/knockback states where vy is explicitly zeroed but the player is not falling.

## Pattern 3: Separate-Axis Collision Order Matters

### Principle
Single-file canvas applications typically use separate-axis collision: resolve X first, then Y. This order creates specific bug vectors:

| Axis | What happens | Bug vector |
|------|-------------|------------|
| X first | Entity moves horizontally, resolves against walls/tiles | If platforms excluded from X, entity enters platform cell |
| Y second | Entity moves vertically, resolves against all tiles including platforms | Platform solidity check fires on now-overlapping cell |

### Debugging Approach
1. Check which collision functions handle X vs Y movement
2. Verify platform/entity exclusion from X matches inclusion in Y
3. Check that solidity conditions in Y are **specific to the tile/entity being tested** (not just "player didn't move up")
4. Check that entity landing conditions require **actual falling** (vy > 0, not >= 0)

## Common Pitfalls

1. **Using `<=` instead of `<` for one-way checks** — `prevY <= curY` is always true under gravity. Use `prevY < curY` for strict downward-only.
2. **Using `vy >= 0` for landing** — vy=0 means standing still. Always use `vy > 0` for landing conditions.
3. **Checking entity movement direction instead of position** — "did entity move down this frame" is different from "was entity above the surface at frame start." The former is fragile; the latter is geometrically precise.
4. **Entity collision not coordinated with tile collision** — AABB landing checks run independently of tile-grid resolution, creating dual-snapping vectors.
