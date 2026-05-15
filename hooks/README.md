# Hooks — Hermes Automation Patterns

This directory contains shell scripts for automation patterns. These scripts do NOT auto-trigger. They must be explicitly invoked via `terminal()`, `cronjob()`, or `execute_code()`.

## How This Replaces Cursor Hooks

Cursor hooks run shell scripts at lifecycle events (stop, afterFileEdit, beforeShellExecution, etc.). Hermes has no automatic hook system. The equivalent capabilities are:

- **`cronjob`** — scheduled recurring or one-shot tasks
- **`terminal(background=True)`** — long-running background processes with notification
- **`AGENTS.md`** — always-on behavioral rules (replacing Cursor's `alwaysApply` rules)

## Available Scripts

| Script | Purpose | Invocation |
|--------|---------|------------|
| `hooks/scripts/grind-tests.sh` | Run tests repeatedly until they pass | `terminal("bash hooks/scripts/grind-tests.sh")` |
| `hooks/scripts/safety-check.sh` | Validate safety constraints | `terminal("bash hooks/scripts/safety-check.sh")` |
| `hooks/scripts/auto-format.sh` | Format code files | `terminal("bash hooks/scripts/auto-format.sh", background=True)` |
| `hooks/scripts/health-check.sh` | Recurring infrastructure health check | `cronjob(action='create', script='hooks/scripts/health-check.sh', schedule='5m', no_agent=True)` |

## Common Patterns

### Test loop (grind until green)

Cursor equivalent: `stop` hook that re-runs tests until they pass.

Hermes equivalent: Use the script or inline loop:

```python
from hermes_tools import terminal
for i in range(10):
    result = terminal("npm test", timeout=120)
    if result["exit_code"] == 0:
        print("Tests passing!")
        break
```

### Safety gates

Cursor equivalent: `beforeShellExecution` hook that blocks dangerous commands.

Hermes equivalent: Already enforced in AGENTS.md safety constraints. No script needed.

### Auto-format after edit

Cursor equivalent: `afterFileEdit` hook that runs prettier.

Hermes equivalent: Include in executor-agent workflow or run:

```
terminal("npx prettier --write src/**/*.ts", background=True, notify_on_complete=True)
```

### Scheduled monitoring

Cursor equivalent: Not directly available; requires external cron.

Hermes equivalent: Use `cronjob`:

```
cronjob(
    action='create',
    script='hooks/scripts/health-check.sh',
    schedule='5m',
    name='health-check',
    no_agent=True
)
```

## Creating Custom Scripts

Place custom shell scripts in `hooks/scripts/`. They can be invoked by:

- `terminal()` for immediate execution
- `cronjob(action='create', script='hooks/scripts/myscript.sh')` for scheduled runs
- `execute_code()` for Python-based automation

## Best Practices

1. Keep scripts fast — long-running hooks slow down the agent.
2. Always handle errors — scripts should exit cleanly with informative output.
3. Use `notify_on_complete` for background processes.
4. Document ownership — note which team owns each script and its rollback path.
5. Keep scope narrow — avoid one script handling unrelated responsibilities.
