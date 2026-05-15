# Using Automation Effectively

This guide covers automation patterns for the Tholem Hermes Kit.

## Hooks in This Kit

The `hooks/` directory contains shell scripts that implement automation patterns. These scripts do NOT auto-trigger. They must be explicitly invoked by the agent via `terminal()`, `cronjob()`, or `execute_code()`.

**This is a fundamental difference from Cursor hooks**, which run automatically at lifecycle events (before file edit, after shell execution, etc.). Hermes has no equivalent automatic hook system.

## What the Kit Ships

| Script | Purpose |
|--------|---------|
| `hooks/scripts/grind-tests.sh` | Run tests repeatedly until they pass |
| `hooks/scripts/safety-check.sh` | Validate safety constraints before operations |
| `hooks/scripts/auto-format.sh` | Format code files after changes |
| `hooks/scripts/health-check.sh` | Recurring infrastructure health check |

## How to Invoke Hook Scripts

### Immediate execution

```
terminal("bash hooks/scripts/grind-tests.sh")
```

### Background execution with notification

```
terminal("bash hooks/scripts/auto-format.sh", background=True, notify_on_complete=True)
```

### Scheduled execution (cron job)

```
cronjob(
    action='create',
    script='hooks/scripts/health-check.sh',
    schedule='5m',
    name='health-check',
    no_agent=True
)
```

### Inline automation (no script needed)

Many automation patterns can be implemented directly without scripts:

```python
# Test loop
from hermes_tools import terminal
for i in range(10):
    result = terminal("npm test", timeout=120)
    if result["exit_code"] == 0:
        print("Tests passing!")
        break
    print(f"Attempt {i+1} failed, fixing...")
```

## Cursor Hook Patterns and Hermes Equivalents

### "Grind until green" (test loop)

Cursor hook: `stop` hook that re-runs tests until they pass.

Hermes equivalent: Use `execute_code` with a loop, `terminal()` in a loop, or the `hooks/scripts/grind-tests.sh` script:

```
terminal("bash hooks/scripts/grind-tests.sh")
```

### Safety gates (block dangerous commands)

Cursor hook: `beforeShellExecution` hook that blocks dangerous commands.

Hermes equivalent: Already enforced in `AGENTS.md` safety constraints. These are always-on system instructions — no script needed.

### Auto-format after edit

Cursor hook: `afterFileEdit` hook that runs prettier.

Hermes equivalent: Include in executor-agent workflow or run manually:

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

## Common Automation Patterns

| Pattern | Implementation |
|---------|---------------|
| Test loops | `execute_code` loop or `grind-tests.sh` |
| Safety gates | AGENTS.md always-on rules (no script needed) |
| Auto-format | `terminal("npx prettier --write ...")` |
| Auto-documentation | `documentation-maintainer` skill |
| Scheduled monitoring | `cronjob` with hook scripts |

## Related

- [Using Subagents](using-subagents.md)
- [RIPER + Subagents Workflow](riper-with-subagents.md)
- [Installation Guide](../INSTALL.md)
