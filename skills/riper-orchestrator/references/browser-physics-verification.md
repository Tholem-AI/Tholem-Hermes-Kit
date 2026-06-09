# Browser Physics Verification for HTML5 Canvas Applications

When you cannot use visual inspection or headless JDOM for physics testing, run frame-by-frame simulations in the browser console. This works for single-file HTML5 canvas applications.

## Setup

1. Open the application file in the browser
2. Verify application state is accessible: `typeof entity !== 'undefined' && typeof update === 'function'`

## Test Patterns

### Horizontal Speed
```js
// Test acceleration from rest
entity.vx = 0; entity.onGround = true; keys['ArrowRight'] = true;
for (let i = 0; i < 60; i++) {
  entity.vx += 1 * 0.05; // ground accel
  if (Math.abs(entity.vx) > 2.5) entity.vx = 2.5;
}
// Check: entity.vx should equal max speed
```

### Jump Peak Height
```js
let vy = -5; // jump velocity
let peak = 0; let ftp = 0;
for (let i = 0; i < 200; i++) {
  vy += 0.07; // gravity
  if (vy > 0 && ftp === 0) ftp = i;
  if (vy < 0) peak += Math.abs(vy);
  if (vy >= 0 && ftp > 0) break;
}
// peak = max height in px, ftp = frames to peak
```

### Friction (Stop Time)
```js
let vx = 2.5; let stop = 0;
for (let i = 0; i < 100; i++) {
  if (vx > 0) vx = Math.max(0, vx - 0.225);
  if (vx === 0) { stop = i; break; }
}
// stop = frames to reach zero from max speed
```

### Full Gameplay Simulation
```js
// Reset entity state
entity.x = 3*T; entity.y = 11*T; entity.vx = 0; entity.vy = 0;
entity.onGround = true; entity.jumps = 0;

let errors = [];
for (let i = 0; i < 100; i++) {
  if (i < 30) keys['ArrowRight'] = true; else keys['ArrowRight'] = false;
  if (i === 30) { prevKeys = {}; keys['Space'] = true; }
  if (i === 35) keys['Space'] = false;
  try { update(); } catch(e) { errors.push(i + ': ' + e.message); }
}
keys = {}; prevKeys = {};
// errors.length === 0 means clean simulation
```

## Key Principles

- Clear `keys` and `prevKeys` after simulation to avoid state leaks
- Use `prevKeys = {}` before fresh press tests so `fresh()` works
- Run `update()` directly — it advances one frame
- Test values should match calculations: `peakHeight = vy^2 / (2*gravity)`
- **Fixed-timestep accumulator** — the application uses `accumulator` to track time. Calling `update()` without advancing `accumulator` may skip physics entirely if `accumulator < TICK_DT`. Either set `accumulator=0` and call `update()` (one tick), or accumulate `accumulator += 1000/TICK_HZ` before each `update()`.
- **TDZ avoidance in browser_console** — each `browser_console` call reuses the same execution context. `const`/`let` declarations from previous turns cause "Identifier already declared" errors. Wrap multi-statement code in an IIFE: `(function(){ ... return result; })()`.

## Frame-by-Frame Tracing

When debugging collision or movement issues, use IIFE-wrapped update loops that log state each frame:
```js
(function(){
  // Setup state
  entity.x=8*T; entity.y=11*T-entity.height/2; entity.vx=0; entity.vy=0; entity.onGround=true;
  entity.dashing=true; entity.abilityTimer=10; entity.dashDir=1; entity.dashPhase=true;
  lastSimTime=performance.now(); accumulator=0;
  let r=[];
  for(let i=0;i<20;i++){
    const cx=Math.floor((entity.x+entity.w/2)/T), cy=Math.floor((entity.y+entity.height/2)/T);
    const t=getTileAt(cx,cy);
    r.push('F'+i+':x='+Math.round(entity.x*10)/10+' cx='+cx+' tile='+(t===10?'SPECIAL':t===1?'SOLID':t===0?'EMPTY':t)+' vy='+entity.vy+' ability='+entity.dashing);
    accumulator+=1000/240;
    update();
    if(applicationState!=='idle'){ r.push('DIED:F'+(i+1)+' c='+deathCause); break; }
  }
  if(applicationState==='idle') r.push('SURVIVED');
  return r.join('|');
})()
```
This produces a single pipe-delimited string showing exactly which frame the state changed.

## JS Syntax Validation

`node --check` on the HTML file directly fails. Correct extraction via Python:
```python
import re
html = open('SOURCE_FILE.html').read()
scripts = re.findall(r'<script(?:\s[^>]*)?>\s*([\s\S]*?)\s*</script>', html)
open('/tmp/check.js', 'w').write('\n'.join(scripts))
```
Then `node --check /tmp/check.js`. DO NOT strip tags with `re.sub(r'<[^>]+>', '', html)` — leaves CSS and text content that produce misleading syntax errors.

## Collision Function Probing

Directly test collision helper functions in the browser console to verify behavior before manual gameplay testing.

### Platform Solidity (`isPlatformSolid` pattern)
```js
// Test platform one-way collision: solid only when entity was above the platform surface
// Note: isPlatformSolid signature varies by implementation:
//   Old (weak): isPlatformSolid(tile, prevY, curY) — direction-based
//   New (correct): isPlatformSolid(tile, prevFeet, gy) — position-based using tile grid row
const p = PLATFORM; // or whatever the platform tile constant is
({
  // Position-based: prevFeet compared against platform tile top (gy * T)
  wasAbove:   isPlatformSolid(p, 100, 4),   // prevFeet=100, gy=4, platTop=128 → true (100 <= 128)
  wasBelow:   isPlatformSolid(p, 140, 4),   // prevFeet=140, gy=4, platTop=128 → false (140 > 128)
  nonPlat:    isPlatformSolid(WALL, 100, 4) // → false (wrong tile type)
})
```
Common pitfall (old pattern): `prevY <= curY` returns true for horizontal movement (`prevY === curY`).
The `prevY + entity.height <= curY + entity.height` form is mathematically identical to `prevY <= curY` (entity.height cancels).
The fix: compare prevFeet (`prevY + entity.height`) against the platform tile's actual surface height (`gy * T`),
not against the entity's own current Y. This is absolute-position, not direction-based.

### Separate-Axis Collision Debugging
Single-file canvas applications typically use separate-axis collision (X then Y). When high-velocity movement (ability, knockback) causes the entity to snap onto objects from the wrong direction:

1. **Identify which collision function handles the fast movement** — it may be a separate `collidesAbility()` vs normal `collidesX()`/`collidesNoPlatform()`
2. **Check if the same function is used for both X and Y** — this is the most common root cause. A function designed for Y-axis checks (with platform solidity) reused for X-axis will make one-way platforms impassable from the side
3. **Check post-movement gravity** — after fast movement ends, gravity (even 0.07 px) + `vy > 0` landing check can snap entity onto objects it was only touching from the side
4. **Check entity AABB vs tile grid resolution** — if collision detects an entity (push-block, enemy) but resolution uses tile-grid snapping (`alignToGridX`), the entity may end up still overlapping the entity in pixel space

### Common Collision Bug Patterns

| Symptom | Root Cause | Fix |
|---------|-----------|-----|
| One-way platform blocks from side | `isPlatformSolid` uses `<=` instead of `<` for Y comparison | `prevY < curY` (strict) |\
| Entity snaps on top after side ability | Post-ability gravity + `vy > 0` landing on entity feet overlap | Resolve entity contact at pixel position before ending ability |\
| Landing fires when standing still | Landing check uses `vy >= 0` instead of `vy > 0` | `vy > 0` (strictly falling) |\
| Entity collision but tile-grid resolution | AABB detects entity but `alignToGridX` resolves to grid | Use pixel AABB center comparison for entity resolution |\
| Ability X-phase entity AABB at Y=0 | `collidesAbility(prevY=null)` coerces null to 0 in `intersects()` | Pass `entity.y` instead of `null` for X-phase collision |\
| Ability vy=0 triggers platform snap | `isPlatformSolid(prevY==curY)` true when vy zeroed during ability | Use position-based check (`prevFeet <= gy*T`) |\
|| Ability through passable-wall kills from gravity drift | Y-axis death check fires during horizontal ability because `prevY !== entity.y` from gravity (0.07 px/tick) | Use position-based guard or remove redundant axis check — see `references/game-loop-state-debugging.md` |\|

See `references/one-way-platform-and-entity-landing.md` for detailed session notes on platform side-entry snapping and entity AABB landing patterns.