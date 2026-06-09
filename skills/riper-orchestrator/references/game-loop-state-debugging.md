# Shared State Variable Debugging

## Technique: Caller Audit for Shared State Variables

When modifying a shared application state variable (e.g., `sharedAnimationState`, `transitioningFlag`, `appState`), always audit ALL callers before declaring work complete.

## Why This Matters

The executor typically only sees the callers in the immediate scope. A second caller outside that scope can cause critical bugs.

### Real Example (May 2026)

The `sharedAnimationState` variable was modified to allow input during fade-out:
- Executor changed `if(sharedAnimationState!==0) return;` to `if(sharedAnimationState===1) return;`
- Executor only checked `_executeTransition()` as the caller of `sharedAnimationState=1`
- **Missed:** `completeSequence()` also set `sharedAnimationState=1` but didn't set `_target`
- Result: fade-in completion called `_executeTransition(-1)` → `levels[-1]` → crash

## Debugging Steps

1. **Identify the state variable** being modified (sharedAnimationState, transitioningFlag, appState)
2. **Grep ALL callers** of the variable:
   ```bash
   grep -n "sharedAnimationState" SOURCE_FILE.html  # find every reference
   grep -n "sharedAnimationState=1" SOURCE_FILE.html  # find every setter
   ```
3. **Trace each caller** to understand what it expects:
   - Does it set related staging variables?
   - Does it expect a specific sequence?
   - Is it called from multiple paths?
4. **Add guards** where callers have different expectations:
   ```javascript
   // Guard: only transition if _target was explicitly set
   if(_target >= 0) { _executeTransition(_target); }
   ```
5. **Verify in reviewer-agent** that all callers are accounted for

## Key Principle

When a state variable is shared across multiple code paths, modifying the state machine affects ALL callers. The reviewer-agent must verify the executor checked every caller, not just the ones in the immediate task scope.
