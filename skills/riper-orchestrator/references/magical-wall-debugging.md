# MAGICAL_WALL Stuck Bug — Debugging Session

## Bug

Player could get permanently trapped inside MAGICAL_WALL tiles. `collidesDash()` skips MAGICAL_WALL during dash, so player phases through. When dash hits WALL behind it, `snapToTileX()` + `endDash()` snap player to WALL boundary — leaving them overlapping MAGICAL_WALL. Normal movement treats MAGICAL_WALL as solid, so player cannot move out.

**Root cause:** Dash death check (`if(P.dashTimer<=0)`) only fires when dash timer expires. `endDash()` called from collision path bypasses it entirely.

## Fix Applied

### Part A — Collision Fix

**X-axis check (line ~1415-1416):** After `snapToTileX` + `endDash` in dash collision resolution, check if player center overlaps MAGICAL_WALL. If yes, `killAndRespawn(..., 'magicalWall')`.

**Persistent safety net (line ~1505-1508):** Per-frame check: `animState==='idle' && !P.dashing && P.vx===0 && P.vy===0 && _getTile(center)===MAGICAL_WALL` → kill.

**Y-axis check REMOVED:** Plan included Y-axis check but reviewer found it killed during ANY dash through MAGICAL_WALL. Gravity drift (`vy=0.07/tick`) made `prevY !== P.y` true even without real Y collision. Player center was legitimately inside MAGICAL_WALL (passing through horizontally), so the check killed them. X-axis check + timer expiry + safety net cover all stuck scenarios.

### Part B — Visual Death Effect

- `deathCause` state variable (null | 'pit' | 'magicalWall')
- `killAndRespawn(msg, duration, cause)` API extension
- `Particles.magicalWallDeath(x, y)` — 28 particles: 18 hex teal/purple fracture shards + 10 white-teal energy sparks
- 'hex' particle shape rendering (6-pointed polygon)
- Hexagonal fracture energy overlay in `renderDeathRespawnAnimation` during dying phase
- `deathCause` reset in respawn completion + `resetGameState()`

## Debugging Technique

### Frame-by-Frame Trace in Browser Console

```javascript
(function(){
  // Reset state
  animState='idle'; animFrame=0; deathCause=null; totalDeaths=0;
  P.x=8*T; P.y=11*T-P.h/2; P.vx=0; P.vy=0; P.onGround=true;
  P.dashing=true; P.dashTimer=10; P.dashDir=1; P.dashPhase=true; P.dashCharge=180;
  let r=[];
  for(let i=0;i<20;i++){
    const cx=Math.floor((P.x+P.w/2)/T), cy=Math.floor((P.y+P.h/2)/T), t=_getTile(cx,cy);
    r.push('F'+i+':x='+Math.round(P.x*10)/10+' cx='+cx+' tile='+(t===10?'MW':t===1?'W':'A')+' dash='+P.dashing+' dT='+P.dashTimer);
    update();
    if(animState!=='idle'){ r.push('DIED:F'+(i+1)); break; }
  }
  return r.join('|');
})()
```

**Output:** `F0:x=256 cx=8 tile=A|F1:x=282.7 cx=9 tile=A|F2:x=309.4 cx=10 tile=A|F3:x=336.1 cx=10 tile=A|F4:x=362.8 cx=11 tile=A|DIED:F5`

### Fixed-Timestep Gotcha

`update()` uses accumulator pattern (`simAcc`). Calling `update()` directly without advancing `simAcc` may skip physics entirely:
- Set `simAcc=0` before calling, OR
- Accumulate: `simAcc += 1000/SIM_HZ` before each `update()`

### browser_console TDZ

Each call shares execution context. `const` from previous calls causes "Identifier already declared." Fix: wrap in IIFE `(function(){...})()`.

### killAndRespawn Override for Logging

```javascript
const origKill = killAndRespawn;
let lastKillArgs = null;
killAndRespawn = function(msg, dur, cause){
  lastKillArgs = {msg, dur, cause};
  return origKill(msg, dur, cause);
};
// ... run update() ...
console.log(lastKillArgs); // Shows what was called
// Restore: killAndRespawn = origKill;
```

## Safety Guards

| Guard | Purpose |
|-------|---------|
| `animState==='idle'` | Prevents death during death/respawn animation |
| `!P.dashing` | Never kill during active dash (player moving through) |
| `P.vx===0 && P.vy===0` | Only kill when truly stuck, not momentarily paused |
| Player CENTER tile (not AABB) | Adjacent standing doesn't trigger — only genuine overlap |

## Key Lesson

**When adding collision/death checks on a secondary axis, test with the PRIMARY movement axis active.** Gravity drift (`vy=0.07/tick`) makes position-based guards fire even without real collisions. Prefer removing redundant checks when existing checks cover the scenario.
