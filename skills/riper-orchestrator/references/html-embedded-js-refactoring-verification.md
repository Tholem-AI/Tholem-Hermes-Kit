# HTML-Embedded JS Refactoring Verification

**Context:** When refactoring large single-file HTML applications (all JS inside `<script>` tags), standard JS linters can't run directly on the HTML. Use these patterns for post-execution verification.

## JS Syntax Verification

Extract the script block and verify syntax via Node:

```bash
# Verify JS syntax inside HTML file
node -e "
const fs = require('fs');
const html = fs.readFileSync('file.html','utf8');
const m = html.match(/<script>([\s\S]*?)<\/script>/);
try { new Function(m[1]); console.log('JS syntax: OK'); }
catch(e) { console.log('JS syntax: ' + e.message); }
"
```

**Why `new Function()` not `compile()`:** Python `compile()` chokes on multi-line comment delimiters with box-drawing characters (═, ─). Node's `new Function()` handles them natively.

## Pattern Verification (Old Eliminated, New Present)

After refactoring, verify old patterns are fully eliminated and new patterns are present:

```python
import re
html = open('file.html').read()

# Old patterns (should be 0)
dead = {
    'oldFuncName': len(re.findall(r'oldFuncName', html)),
    'oldPattern': len(re.findall(r'oldPattern', html)),
}

# New patterns (should be >0)
new = {
    'newFuncName': len(re.findall(r'newFuncName', html)),
    'newPattern': len(re.findall(r'newPattern', html)),
}

for k,v in {**dead, **new}.items():
    status = "PASS" if (v == 0 and k in dead) or (v > 0 and k not in dead) else f"FAIL ({v})"
    print(f"  {k}: {v} [{status}]")
```

## Key Count Verification

```bash
# Count functions, verify new ones present
grep -c '^function \w+' file.html

# Verify specific functions exist
grep -c 'function handleDeath' file.html
grep -c 'function endAbility' file.html

# Verify old patterns gone
grep -c 'spawnEffect' file.html  # should be 0
grep -c 'Date\.now()' file.html     # should be 1 (the cache line)
```

## Session Example: Single-File HTML App Refactoring (2026-05-16)

- **1152 → 1204 lines** (+52 net from extraction functions/constants)
- **6 slices executed sequentially** (all modify same file)
- **Verification gates per slice:** JS syntax, function count, old pattern elimination, new pattern presence
- **Result:** Zero critical/high findings across all slices

## Pitfalls

1. **Don't use Python `compile()` on raw HTML** — box-drawing comment characters cause syntax errors. Extract script block first.
2. **Don't skip the "old pattern = 0" check** — partial refactors leave ghost references that cause subtle bugs.
3. **Date.now() cache check** — after caching `const now = Date.now()`, verify exactly 1 occurrence (the cache line itself). Finding 0 means the cache line was also replaced; finding 2+ means some sites were missed.
4. **grep word boundaries matter** — searching for `BLOCK` may match `PUSH_BLOCK` or `BLOCK SYSTEM`. Use `\bBLOCK\b` in regex or `grep -w BLOCK` for word-boundary matching.
