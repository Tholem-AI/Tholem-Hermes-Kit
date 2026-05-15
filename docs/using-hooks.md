# Using Automation Effectively

This guide covers deterministic lifecycle controls and safe automation patterns for the Tholem Hermes Kit.

## What Are Hooks in Cursor?

In Cursor, hooks are external scripts defined in `.cursor/hooks.json`. They communicate with Cursor via JSON over stdin/stdout and provide deterministic lifecycle controls.

The kit ships an empty template by design — hook behavior is opt-in.

## Hermes Equivalents

Hermes does not use Cursor's hook system, but provides equivalent capabilities through:

1. **Cron jobs** — `cronjob` tool for recurring or one-shot scheduled tasks
2. **Background processes** — `terminal(background=True)` for long-running operations
3. **AGENTS.md instructions** — Always-on behavioral rules (replacing Cursor's `alwaysApply` rules)

## Common Cursor Hook Patterns and Hermes Equivalents

### "Grind until green" (test loop)

Cursor hook:

```json
{
  "stop": [{"command": ".cursor/hooks/grind.sh"}]
}
```

```bash
#!/bin/bash
if npm test; then
  echo '{"action": "stop"}'
else
  echo '{"followup_message": "Tests are still failing. Keep fixing."}'
fi
```

Hermes equivalent:

```python
# In a delegate_task or direct execution:
while True:
    result = terminal("npm test", timeout=120)
    if result["exit_code"] == 0:
        break
    # Agent continues fixing and re-running
```

Or use a cron job for recurring checks:

```
cronjob(action='create', script='npm test && echo "Tests passing" || echo "Tests failing"',
        schedule='5m', model={'model': 'small-model'})
```

### Safety gates (block dangerous commands)

Cursor hook:

```bash
#!/bin/bash
if echo "$command" | grep -qE 'rm -rf /|sudo rm'; then
  echo '{"action": "block"}'
else
  echo '{"action": "allow"}'
fi
```

Hermes equivalent:

Already enforced in `AGENTS.md` safety constraints:

> Do not perform destructive or history-rewriting git operations unless explicitly requested by the user.

These are always-on system instructions, not optional hooks.

### Auto-format after edit

Cursor hook:

```bash
#!/bin/bash
file=$(echo "$input" | jq -r '.file // empty')
if [[ "$file" == *.ts || "$file" == *.tsx ]]; then
  npx prettier --write "$file"
fi
```

Hermes equivalent:

Include formatting as part of the executor-agent workflow:

> After writing code files, run `npx prettier --write <file>` on TypeScript files.

Or use a background process:

```python
terminal("npx prettier --write src/**/*.ts", background=True, notify_on_complete=True)
```

## Creating Custom Automation

For custom automation patterns, use the `hooks/` directory in this kit:

- `hooks/README.md` — Documents your project-specific automation
- `hooks/scripts/` — Shell scripts for recurring tasks
- `hooks/cron/` — Cron job configurations as reference

## Best Practices

1. **Keep automation fast** — Long-running hooks can slow down the agent. Prefer targeted checks.
2. **Prefer fail-closed behavior for safety** — Better to block than silently allow.
3. **Test automation in isolation** — Run scripts manually with sample inputs before relying on them.
4. **Document ownership** — Note which team owns each automation and its rollback path.
5. **Keep scope narrow** — Avoid one script handling unrelated responsibilities.

## Common Patterns

- **Test loops** — Keep running tests/linting until everything passes
- **Safety gates** — Block dangerous commands or file operations
- **Auto-documentation** — Update docs after significant changes
- **Scheduled monitoring** — Recurring health checks on infrastructure

## Related

- [Using Subagents](using-subagents.md)
- [RIPER + Subagents Workflow](riper-with-subagents.md)