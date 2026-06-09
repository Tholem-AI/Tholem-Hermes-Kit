# chamber_diff.py Parsing Patterns

**Source:** Session 2026-05-20 — Chamber 0 (Awakening) replacement required 3 executor iterations to resolve --strict false mismatches.

## Problem

`tools/chamber_diff.py --strict` parses golem.html chamber IIFEs using regex patterns to extract tile assignments. Idiomatic JS that a human would write often does not match these patterns, causing the tool to report false mismatches even when the grid is correct.

## Required Formatting

### 1. Braces on y-loops

**FAILS** (no braces — parser misses multi-statement y-loops):
```js
for(let y=0;y<2;y++) g[y][w-1]=WALL;
```

**PASSES** (braces required for `multi_for_y` / `multi_for_range_y` patterns):
```js
for(let y=0;y<2;y++){g[y][w-1]=WALL;}
```

This applies to ALL y-loops, even single-statement ones. The parser uses `multi_for_y` and `multi_for_range_y` regex groups that expect braces.

### 2. Literal numbers instead of `w-1` in direct assignments

**FAILS** (parser does not resolve `w-1` in direct tile assignments):
```js
g[2][w-1]=DOOR_D;
```

**PASSES** (use literal column number):
```js
g[2][24]=DOOR_D;
```

The parser CAN handle `w-1` inside loop bounds (e.g., `for(let x=0;x<w;x++)`) but NOT in direct `g[row][w-1]` assignments. Use `24` explicitly.

### 3. Explicit loop bounds instead of `x<w`

**MAY FAIL** (parser may not resolve `w` in all loop contexts):
```js
for(let x=12;x<w;x++) g[13][x]=WALL;
```

**PASSES** (explicit bounds):
```js
for(let x=12;x<25;x++) g[13][x]=WALL;
```

The parser handles `x<w` in full-width loops like `for(let x=0;x<w;x++)` but may miss partial-range loops with `x<w`. Use explicit `x<25` for safety.

## Quick Checklist

Before running `--strict`, verify the chamber IIFE:

- [ ] All `for(let y=...)` loops have braces `{}`
- [ ] Direct assignments use literal numbers: `g[2][24]` not `g[2][w-1]`
- [ ] Partial-range x-loops use explicit bounds: `x<25` not `x<w`
- [ ] Full-range x-loops (`x=0;x<w;x++`) are acceptable
- [ ] Full-range y-loops (`y=0;y<h;y++`) are acceptable with braces

## Example: Correct vs Incorrect

**INCORRECT (fails --strict):**
```js
  for(let x=0;x<w;x++){g[14][x]=WALL;g[0][x]=WALL;}
  for(let y=0;y<h;y++) g[y][0]=WALL;
  for(let y=0;y<2;y++) g[y][w-1]=WALL;
  g[2][w-1]=DOOR_D;
  for(let x=12;x<w;x++) g[13][x]=WALL;
```

**CORRECT (passes --strict):**
```js
  for(let x=0;x<w;x++){g[14][x]=WALL;g[0][x]=WALL;}
  for(let y=0;y<h;y++){g[y][0]=WALL;}
  for(let y=0;y<2;y++){g[y][w-1]=WALL;}
  g[2][24]=DOOR_D;
  for(let x=12;x<25;x++) g[13][x]=WALL;
```

## Why This Exists

The `chamber_diff.py` tool is a static analysis tool that parses JS source to reconstruct grids. It uses regex patterns rather than a full JS interpreter. The patterns are designed for the 9-step construction convention style but require specific formatting to match.
