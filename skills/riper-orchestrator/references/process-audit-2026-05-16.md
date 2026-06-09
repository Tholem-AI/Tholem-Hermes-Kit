# Process Audit — Dash Rewrite Session (May 16, 2026)

## What happened

User requested "improve the dash skill with full riper orchestration and associated agents/skills." Agent executed directly without RIPER phase flow.

## Failures

1. **RIPER orchestration skipped** — Did not invoke `riper-orchestrator` despite explicit "full riper" trigger phrase
2. **Agent delegation incomplete** — Only `research-agent` used; `planner-agent`, `executor-agent`, `reviewer-agent` never called
3. **Documentation-maintainer not triggered** — AGENTS.md rules 4/5/7 mandate docs alignment; was only done after user asked
4. **Roadmap-updater not triggered** — Same; ROADMAP.md is canonical lifecycle surface per AGENTS.md

## Root cause

Trigger phrases "full riper orchestration" and "associated agents/skills" were not recognized as mandatory RIPER invocation. Agent treated task as direct implementation rather than phased delegation.

## Corrected workflow

For "improve X with full riper orchestration":

1. Load `riper-orchestrator` skill
2. **Research**: `delegate_task` with `research-agent`
3. **Plan**: `delegate_task` with `planner-agent`
4. **Execute**: `delegate_task` with `executor-agent`
5. **Review**: `delegate_task` with `reviewer-agent`
6. **Documentation close**: Load `documentation-maintainer` + `roadmap-updater`
7. Commit with descriptive message

## Lesson embedded

- `riper-orchestrator/SKILL.md` patched with mandatory trigger phrases section
- `riper-orchestrator/SKILL.md` patched with mandatory close process
- `riper-orchestrator/SKILL.md` patched with expanded common pitfalls
- Memory entry added for RIPER compliance rule
