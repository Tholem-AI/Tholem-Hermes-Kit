# Hooks — Hermes Automation Patterns

This directory contains Hermes-equivalent automation patterns that replace Cursor's shell-script hooks.

## How This Replaces Cursor Hooks

Cursor hooks run shell scripts at lifecycle events (stop, afterFileEdit, beforeShellExecution, etc.). Hermes provides equivalent capabilities through:

- **`cronjob`** — scheduled recurring or one-shot tasks
- **`terminal(background=True)`** — long-running background processes with notification
- **`AGENTS.md`** — always-on behavioral rules (replacing `alwaysApply` rules)

## Available Patterns

### Test loop (grind until green)

**Cursor equivalent**: `stop` hook that re-runs tests until they pass.

**Hermes equivalent**: Use `execute_code` with a loop or a cron job:

```python
from hermes_tools import terminal
import time

max_attempts = 10
for i in range(max_attempts):
    result = terminal("npm test", timeout=120)
    if result["exit_code"] == 0:
        print("Tests passing!")
        break
    print(f"Attempt {i+1} failed, fixing...")
    time.sleep(1)
else:
    print("Tests still failing after max attempts")
```

### Safety gates

**Cursor equivalent**: `beforeShellExecution` hook that blocks dangerous commands.

**Hermes equivalent**: Already enforced in `AGENTS.md` safety constraints. No hook needed — the agent follows these rules always-on.

### Auto-format after edit

**Cursor equivalent**: `afterFileEdit` hook that runs prettier.

**Hermes equivalent**: Include in executor-agent workflow or use background terminal:

```python
from hermes_tools import terminal
terminal("npx prettier --write 'src/**/*.ts'", background=True, notify_on_complete=True)
```

### Scheduled monitoring

**Cursor equivalent**: Not directly available; requires external cron.

**Hermes equivalent**: Use `cronjob`:

```python
# Recurring health check every 5 minutes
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

1. **Keep scripts fast** — Long-running hooks slow down the agent
2. **Always handle errors** — Scripts should exit cleanly with informative output
3. **Use notify_on_complete** — For background processes, get notified when done
4. **Document ownership** — Note which team owns each script and its rollback path
5. **Keep scope narrow** — Avoid one script handling unrelated responsibilities
