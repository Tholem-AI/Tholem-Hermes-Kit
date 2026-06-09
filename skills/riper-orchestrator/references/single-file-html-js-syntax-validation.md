# Single-File HTML — JS Syntax Validation

## Problem

`node --check` cannot parse `.html` files directly — it only validates pure JS. Single-file HTML applications embed JS inside `<script>` tags.

## Solution

Extract the embedded JS, write to temp file, then check:

```python
import re, subprocess
with open('app.html') as f:
    html = f.read()
match = re.search(r'<script>\s*(.*?)\s*</script>', html, re.DOTALL)
if match:
    with open('/tmp/check.js', 'w') as f:
        f.write(match.group(1))
    result = subprocess.run(['node', '--check', '/tmp/check.js'], capture_output=True, text=True)
    # result.returncode == 0 means valid JS syntax
```

## Pitfalls

- Multiple `<script>` tags: extract each separately or concatenate (order matters for hoisting)
- Inline `</script>` inside strings/regex will break the regex — rare but possible
- `node --check` only validates syntax, not runtime correctness

## Runtime verification in browser

After `node --check` passes, serve the file locally and test application logic via `browser_console(expression=...)` — this runs arbitrary JS in the page context with full access to globals, DOM, and application state.

Pattern (single-file HTML5 canvas application):

1. Start local server: `python3 -m http.server <port>` (background)
2. Navigate: `browser_navigate(url='http://localhost:<port>/file.html')`
3. Check errors: `browser_console(clear=True)` — must be clean
4. Test constants/variables: `browser_console(expression='CONST_A + "," + CONST_B')`
5. Test state machines: mutate globals and step through logic:
   ```js
   // Simulate 180 frames of a phase transition
   for(let i=0;i<180;i++) { applicationTick(); }
   queue[0].phase  // should have advanced
   ```
6. Test queue/deque behavior: push items, run ticks, verify shift
7. Test alpha math: compute `elapsed / PHASE_DURATION` at known offsets
8. Kill server after tests

Advantage over `node --check`: validates actual runtime behavior — phase transitions, queue ordering, alpha calculations, guard conditions — not just syntax.

## Related

- `references/html-embedded-js-refactoring-verification.md` — structural verification post-refactor
