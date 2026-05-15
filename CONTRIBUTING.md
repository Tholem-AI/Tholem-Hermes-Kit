# Contributing to Tholem-Hermes-Kit

This repository maintains the 2026 Tholem Hermes runtime framework, ported from the [Tholem Cursor Kit](https://github.com/Tholem-AI/Tholem-Cursor-Kit).

## Contribution Scope

- Runtime behavior belongs in `agents/` and `skills/`.
- System instructions live in `AGENTS.md`.
- User-facing guidance belongs in `docs/`.
- Keep runtime artifacts concise, operational, and free of tutorial bloat.

## Workflow Expectations

1. Keep agent/skill boundaries clear and avoid duplicated policy logic.
2. Keep documentation aligned with actual runtime behavior.
3. Keep changes small, reviewable, and evidence-backed.
4. Flag contradictions or unclear behavior before continuing broad edits.

## Pull Request Guidelines

- Keep changes small and reviewable.
- Explain why runtime behavior changed, not just what changed.
- Update relevant docs when behavior or usage expectations shift.
- Ensure SKILL.md files follow Hermes frontmatter conventions (name, description, version, author, license, metadata).

## Quality Expectations

- Validate modified flows with appropriate checks for the affected scope.
- Avoid introducing stale references to removed or deprecated surfaces.
- Cross-referenced skills must resolve (check `metadata.hermes.related_skills`).

## Documentation References

- [Docs Index](docs/README.md)
- [Using Subagents](docs/using-subagents.md)
- [Using Automation Effectively](docs/using-hooks.md)
- [RIPER + Subagents Workflow](docs/riper-with-subagents.md)
- [Bootstrap Flow Deep Dive](docs/bootstrap-flow.md)
