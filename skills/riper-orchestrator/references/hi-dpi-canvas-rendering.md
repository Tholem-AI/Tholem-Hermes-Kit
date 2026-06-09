# Hi-DPI Canvas Rendering

Split canvas backing store from CSS layout size for crisp pixel rendering on Retina/HiDPI displays.

## Pattern (screen-filling, DPR-based)

```js
// Internal render scale — use devicePixelRatio, cap at 2 for perf
var _dpiScale = 0;  // sentinel: 0 ensures first applyScale() always runs
function computeDpiScale(){
  return Math.min(2, Math.max(1, window.devicePixelRatio || 1));
}

// In resize handler:
(function(){
  var gw = document.getElementById('game-wrapper');
  var _wrapperScale = 0;
  function applyScale(){
    var rs = computeDpiScale();
    var ws = Math.min(window.innerWidth / W, window.innerHeight / (H + 32)); // 32 = HUD height
    if(rs === _dpiScale && Math.abs(ws - _wrapperScale) < 0.0001) return;
    _dpiScale = rs;
    _wrapperScale = ws;
    C.width = W * rs; C.height = H * rs;    // backing store
    C.style.width = W + 'px';               // CSS layout
    C.style.height = H + 'px';
    gw.style.transform = 'scale(' + ws.toFixed(4) + ')';  // viewport fit
  }
  applyScale();
  window.addEventListener('resize', applyScale);
})();

// In render() — FIRST draw command:
X.setTransform(_dpiScale, 0, 0, _dpiScale, 0, 0);
X.fillStyle = bg; X.fillRect(0, 0, W, H);
// ... all existing draw calls remain in WxH coordinates
```

## Alternative: integer viewport snap (letterboxing)

```js
// s = integer, application letterboxes on one axis
var s = Math.max(1, Math.floor(Math.min(innerWidth/W, innerHeight/H)));
// Same backing store + layout + transform as above, but ws = s (integer)
// PRO: no fractional interpolation at all. CON: application does NOT fill screen.
```

## Why DPR-based for screen-filling applications

| Approach | Screen fill | Crispness | Complexity |
|----------|-------------|-----------|------------|
| Original (no Hi-DPI) | Yes | Fractional blur | Simple |
| DPR internal + fractional wrapper | Yes | Sharper (2x source) | Moderate |
| Integer snap (both) | No (letterbox) | Perfect crisp | Moderate |

## Integration checklist

- [ ] `C.width/C.height` set to `W * s, H * s`
- [ ] `C.style.width/height` set to `W + 'px'` (CSS stays at application coords)
- [ ] `X.setTransform(s, ...)` called in render() as FIRST draw command
- [ ] Early return in resize guard prevents unnecessary re-creation
- [ ] `_dpiScale` sentinel is `0` (not `1`) so first call always runs
- [ ] `image-rendering: pixelated` preserved in CSS
- [ ] `getBoundingClientRect()` click handlers still work (reads CSS layout)
- [ ] `X.save()/restore()` blocks work unchanged (save captures setTransform)
- [ ] Wrapper transform handles viewport fit independently from render scale

## Pitfalls

1. **Setting `C.width` clears context** — must re-apply `setTransform` each frame
2. **Sentinel initialization** — `_dpiScale = 0` not `1`, or first applyScale() is skipped
3. **Integer snap letterboxes** — use DPR-based if application must fill screen
4. **Do NOT multiply DPR by wrapper scale** — they operate at different stages
5. **Cap at 2** — higher DPR costs quadratically with diminishing visual returns
