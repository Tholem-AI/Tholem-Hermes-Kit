# Post-Refactor Browser Verification for Single-File HTML Applications

After refactoring a single-file HTML application (reorganization, dead code removal, structural changes), verify the application still loads and runs correctly using the browser. This supplements browser-physics-verification.md (which covers physics testing) by focusing on structural integrity checks.

## Quick Verification Checklist

Open the game in browser, then run in browser_console:

```js
// Structural verification — paste as single expression
var r = {};
r.canvas = document.getElementById('c').width + 'x' + document.getElementById('c').height;
r.context = typeof X !== 'undefined';
r.state = typeof appState !== 'undefined' ? appState : 'missing';
r.levels = typeof levels !== 'undefined' ? levels.length : 0;  // or whatever your level/data structure is called
r.entity = typeof entity !== 'undefined' ? {level: entity.level, x: entity.x, y: entity.y} : 'missing';
r.loop = typeof loop === 'function';
JSON.stringify(r, null, 2)
```

Expected output for a healthy application:
- canvas: "800x480" (or whatever dimensions)
- context: true
- state: "playing" (or "ending", "paused")
- levels: N (expected count, e.g. 6)
- entity.level: 0 (starting level)
- loop: true

Also check `browser_console()` (no args) for zero JS errors.

## JS Syntax Validation (Node.js)

Before browser testing, validate that the reorganized JavaScript parses without syntax errors:

```python
import re, subprocess
with open('SOURCE_FILE.html') as f: html = f.read()
script = re.search(r'<script>([\s\S]*?)</script>', html).group(1)
# Verify syntax by checking Node reports no SyntaxError
r = subprocess.run(['node', '-e', script], capture_output=True, text=True, timeout=10)
if 'SyntaxError' in r.stderr:
    print("SYNTAX ERROR:", r.stderr[:500])
else:
    print("JS syntax: VALID")
```

## Function Count Verification

After refactoring, verify all expected functions are present:

```js
// Count function declarations in the page context
// NOTE: Replace the expected list with your application's actual global functions
var expected = ['[list-your-application-global-functions-here]'];
var missing = expected.filter(f => typeof window[f] !== 'function');
missing.length === 0 ? 'All ' + expected.length + ' functions present' : 'MISSING: ' + missing.join(', ')
```

## Dead Code Confirmation

```js
// Verify removed function is truly gone
typeof window['[removed_function_name]'] === 'undefined'  // should be true
```

## Key Principles

- Check `browser_console()` output first — zero JS errors is the minimum bar
- Verify application state reflects a loaded application (appState='playing', entity has valid position)
- Verify level count matches expected count (regression check)
- Verify loop function exists (application is running)
- If vision is unavailable, console-based verification is sufficient for structural checks
- Clear browser cache (hard refresh Ctrl+Shift+R) before each test to avoid stale file
