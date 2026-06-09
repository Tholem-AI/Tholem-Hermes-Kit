# Executor-Agent Timeout Prevention

**Source:** Session analysis of large single-file refactor timeout (2026-05-16)
**Updated:** 2026-05-16 — sequential delegation preference, 1200s timeout

## Configuration

`delegation.child_timeout_seconds` — default **1200s** (20 minutes). Set in `~/.hermes/config.yaml` under `delegation:`.

## Trigger Condition

Executor-agent times out after the configured timeout. Most common when a single delegated task must output >500 lines in one `write_file()` call.

## Root Cause Pattern

A single `delegate_task` bundles multiple execution tasks, one of which requires rewriting an entire large file (1000+ lines). The subagent spends its entire budget reading context, planning the rewrite, and generating output — never completing.

## Prevention Rules (class-level)

### Rule 1: Split complex execution into sequential delegate_task calls
Split large execution plans into multiple sequential subagent calls, each handling a focused slice:
1. Dead code removal (surgical, small output)
2. Structural reorganization (can use patch() for reordering)
3. Redundancy fixes (targeted edits)
4. Documentation updates (independent, parallelizable)

Each slice stays within the timeout budget because the output is bounded.

### Rule 2: Parallel independent tasks
Split independent tasks (docs, templates, reports) into parallel subagents while keeping sequential tasks chained. Use the `tasks` array in `delegate_task` for parallelism.

### Rule 3: Prefer `patch()` for structural reorganizations
When most code stays the same but needs reordering, use targeted `patch()` calls instead of one massive `write_file()`:
- Add section delimiter comments (small patches)
- Cut-and-paste blocks using patch() with unique anchor strings
- Remove dead code with patch()

Each patch is atomic, reversible, and has a smaller token payload.

### Rule 4: Research phase flags large files
When the research agent discovers a file >500 lines will need significant changes, flag this in the handoff so the planner can structure tasks as sequential delegation slices.

## Recovery Procedure (if timeout occurs)

1. Check what code changes were already applied (read the affected files)
2. Verify changes directly (syntax check, browser console, etc.)
3. **Prefer re-delegating** a smaller focused slice over orchestrator self-execution
4. **Last resort only:** orchestrator self-executes remaining work

**User preference:** The orchestrator should delegate first, always. Self-execution is the absolute last resort when all delegation paths are exhausted.

## See Also

- Pitfall #8 in riper-orchestrator SKILL.md (concise version)
- executor-agent SKILL.md (execution contract and validation gates)
