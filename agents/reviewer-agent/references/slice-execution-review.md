# Slice Execution Review

Post-execution verification that a specific set of planned changes was correctly applied without introducing regressions. Used after an executor completes a slice and before declaring it release-ready.

## When to Use

- An executor claims a slice is done; you need to verify
- Reviewing targeted changes (dead code removal, refactoring, bug fix) — NOT a full code audit
- You have a plan that specifies exactly what should change

## Verification Workflow

### 1. Load the Plan

Read the slice definition from the master plan or handoff. Know exactly what was supposed to change:
- Which functions/variables were removed, added, or modified
- Expected line count change
- Validation gates listed in the plan

### 2. Search for Removed Symbols

For every symbol that was supposed to be removed (functions, variables, constants):

```
search_files(pattern="symbolName", target="content", path="project_dir")
```

- **Zero matches in code** = pass
- **Matches only in docs/plans** = acceptable (docs describe what was found/removed)
- **Matches in active code** = FAIL — orphaned reference

Also check `docs/` directory separately for orphaned references:
```
search_files(pattern="symbolName", path="docs/")
```

### 3. Check Each Removal Site

Read the code surrounding each deletion point. Verify:
- No dangling braces, brackets, or commas
- No orphaned `if`/`else` branches
- No empty gaps where code used to be
- Comments updated if they referenced the removed code
- Function signatures and call chains are intact

Read ~15-25 lines around each removal site.

### 4. Verify Line Count

```
wc -l <file>
```

Compare against expected. The plan should state the expected line change. Mismatches indicate either an incomplete removal or an accidental deletion.

### 5. Live Verification

For web projects (HTML/JS):
- Serve the file via `python3 -m http.server`
- Navigate to the page in browser
- Check console for JS errors: `browser_console`
- Verify canvas/app renders: `browser_console(expression="document.querySelector('canvas')")`

For other project types, run the equivalent live check (test suite, lint, build).

### 6. Cross-Check Documentation

Check these files for references to removed/changed symbols:
- `docs/Project-Reference.md` — should be clean
- `ROADMAP.md` — may contain historical mentions (acceptable, low severity)
- `master-improvement-plan.md` — expected to reference removed items (analysis context)

### 7. Compile Findings

Order by severity:
1. **Critical** — orphaned references that cause runtime errors
2. **High** — broken logic, missing functionality
3. **Medium** — documentation gaps, incomplete cleanup
4. **Low** — cosmetic doc artifacts, historical references in ROADMAP

State explicit release-readiness recommendation: **APPROVE** / **REQUEST CHANGES** / **BLOCK**.

## Common Pitfalls

- **Trusting the executor's self-report.** Always verify independently. A claim of "removed all references" should be proven by search, not accepted.
- **Missing the used vs unused distinction.** When removing one of two similar functions (e.g., `easeOutBack` vs `easeOutCubic`), verify the survivor is still called.
- **Only checking code, not docs.** Orphaned doc references are low severity but should still be flagged.
- **Skipping the live check.** Syntax errors or subtle breakage can exist even if the plan looks correct on paper.
- **search_files silently failing on HTML files with Windows line endings (CRLF).** The `search_files` tool can return zero matches for HTML files with `\r\n` line endings. Always fall back to `grep -n "pattern" file.html` via terminal when search_files returns unexpected zero results on HTML files.

## Helper Extraction Verification (Refactoring Slices)

When the slice extracts duplicated logic into a shared helper function, verify these five things in order:

1. **Helper exists and is correct** — Read the helper definition. Confirm it captures all the logic from the original duplicated sites.
2. **Old pattern is fully removed** — Search for the old pattern (e.g., `grep -n "for.*in.*prevKeys"`). Zero matches in active code = pass.
3. **Call sites are correct** — Find every call to the helper (`grep -n "helperName"`). Confirm the count matches the number of original duplication sites + 1 definition. Each call site should be where the old logic used to be.
4. **Helper is in the right section** — Check that it lives in the designated section (e.g., UTILITIES, not inline inside update()).
5. **Dependent functions still work** — If other code reads the state the helper manages (e.g., `fresh()` reads `prevKeys`), verify the new approach is semantically equivalent. A spread copy `{...keys}` is equivalent to a `for...in` copy for fresh-press detection because `fresh()` only reads keys currently present in `keys`.

## Report Template

```
## Slice N Review Report: <Title>

### Verification Results

1. <Item> — REMOVED/UNCHANGED (details)
2. <Item> — REMOVED/UNCHANGED (details)
...

### Surrounding Code Integrity
- Site 1: INTACT (brief description)
- Site 2: INTACT (brief description)

### Line Count
- Before: N, After: M (change of K)

### Live Verification
- JS errors: 0 / N (list if any)
- App loads: YES / NO

### Findings Ordered by Severity

| # | Severity | Finding |
|---|----------|---------|
| 1 | ... | ... |

### Release-Readiness Recommendation: APPROVE / REQUEST CHANGES / BLOCK
```
