---
name: bootstrap-project
description: Use when bootstrapping a project from requirements and design artifacts for initial setup, placeholder population, or roadmap initialization.
version: 1.0.0
author: Tholem Labs
license: MIT
metadata:
  hermes:
    tags: [bootstrap, initialization, setup, roadmap, constraints]
    related_skills: [documentation-maintainer, roadmap-updater, riper-orchestrator]
---

# bootstrap-project

## Overview

Bootstrap a project from available design and requirements inputs with review-first output. This skill turns a blank or partially documented project into a fully initialized workspace with minimal effort.

## When to Use

- Use when initializing a project baseline or reconciling missing setup artifacts.
- Use when you have design documents, PRDs, ADRs, or requirements and want the agent to infer tech stack, quality commands, and initial task list.
- Use when bringing an existing project into alignment with governance requirements (missing docs/, ROADMAP.md, File-Structure-Reference.md, etc.).
- Don't use for incremental changes — this is for initial project setup or major re-initialization.

## Existing project mode

When the project already has work (design docs, tools, skills, state reports):

1. **Read ALL existing artifacts before generating anything** — design docs, state reports, existing governance files, profile configs, tools, skills, templates.
2. **Infer constraints from actual code** — not just design docs. Check tool I/O patterns, skill specs, and config values to determine what actually exists vs. what was planned.
3. **Cross-reference state reports** — if a Phase_N_State_Report.md exists, use its gap analysis as the primary input for ROADMAP.md checkpoints.
4. **Do NOT treat design docs as ground truth** — design docs describe intent; actual implementation may differ. Verify against existing files.
5. **Generate docs that reflect reality** — File-Structure-Reference.md must match actual tree; Project-Constraints.md must be sourced from actual config files, not just design doc assertions.
6. **Flag stale artifacts** — note duplicate directories, outdated line counts, broken path references in the review summary.
7. **Update ROADMAP.md with both completed AND remaining work** — use the state report's completion percentage and gap analysis as the foundation.

## Inputs

- `requirements.md` and/or design docs if present
- Existing repository structure and configuration files

## Required behavior

1. Infer initial runtime context from explicit project artifacts.
2. Ensure `docs/` exists when missing.
3. Initialize or update `ROADMAP.md` with deterministic checkpoints.
4. Create `README.md` only if it does not already exist.
5. Generate `docs/File-Structure-Reference.md` from observed repository structure.
6. Generate `docs/Project-Constraints.md` from requirements/design artifacts and detected project configuration files.
7. Create project-scoped `AGENTS.md` — copy the Kit governance template and adapt it to the project's actual stack, safety rules, and quality gates. This file is required for AGENTS.md compliance (Hermes loads AGENTS.md from the project CWD only; it does NOT walk parent directories).
8. Propose placeholder population and generated-document changes with evidence.
9. Present a reviewable change summary before final acceptance.

## Guardrails

- Label assumptions clearly when evidence is missing.
- Label inferred constraints and structure assumptions explicitly in generated docs.
- Do not silently overwrite existing governance decisions.
- Do not overwrite an existing `README.md` during bootstrap.
- Prefer minimal safe defaults when uncertainty remains.

## Inference precedence

Bootstrap infers information from:

1. Explicit project documents (`design-doc.md`, `requirements.md`, PRD, ADR, architecture notes)
2. Detected configuration files (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, etc.)
3. Conservative fallback defaults (clearly labeled as assumptions) when evidence is incomplete

## Mandatory review gate

Bootstrap **never** applies changes silently. The user must:

- Review the proposed `ROADMAP.md` and documentation
- Approve or modify the inferred tech stack and quality commands
- Confirm any assumptions the bootstrap made
- Ensure existing `README.md` content is preserved

## Reference files

- `templates/AGENTS.md` — governance template for project-scoped AGENTS.md. Adapt the placeholders before writing.
- `../references/writing-permissive-governance.md` — guide for writing constraints that describe current state without blocking development.

Do NOT write project-specific conventions, bug notes, or session artifacts into the Kit's shared skill directory (e.g., `skills/bootstrap-project/references/`). Those files pollute the Kit for all users. Project-specific documentation belongs in the target project's `docs/` directory.

## Common Pitfalls

1. **Silently overwriting README.md** — Always check if `README.md` exists before creating. Bootstrap should only create it when missing.
2. **Treating fallback defaults as facts** — Infer constraints are labeled as assumptions. Never present fallback versions as mandatory policy targets.
3. **Skipping the review gate** — Present a reviewable change summary before final acceptance. Never apply changes silently.
4. **Ignoring existing governance** — Do not overwrite existing governance decisions without explicit user approval.
5. **Bootstrapping existing projects as if blank** — When a project already has work, read all artifacts first. Design docs are intent, not ground truth. Verify against actual files, tools, and state reports before generating any governance docs.
6. **Missing stale artifact detection** — Check for duplicate directories (underscore vs hyphen naming), outdated line counts in File-Structure-Reference.md, and broken path aliases (/workspace/ that doesn't resolve). Flag these in the review summary.
7. **Writing project-specific artifacts into skill references** — Do NOT use `skill_manage write_file` to store project-specific conventions, bug fixes, or tool-building notes inside the skill's `references/` directory. Those are project artifacts that belong in the project's own `docs/` directory. The skill's `references/` directory is for class-level reusable knowledge only. If you catch this happening, delete the files from the skill directory immediately.
8. **Missing project-scoped AGENTS.md** — Hermes loads AGENTS.md from the project CWD only; it does NOT walk parent directories. A project without its own AGENTS.md has no governance. Always create it during bootstrap.
9. **Overly restrictive constraints** — Governance rules and Project-Constraints.md must not block normal development. Write constraints as "current state" descriptions (e.g., "Current component count: 12 types (e.g., tile types, element categories)") rather than hard prohibitions (e.g., "No new component types"). Use "requires approval via governance rule 1" instead of "is not allowed." Safety rules must explicitly ALLOW normal feature work — a rule like "Do not modify the primary source for architectural changes" will block all code edits. Phrase as "Do not modify for architectural changes (splitting files, changing module system). Normal feature work, bug fixes, and component edits are allowed."
10. **Dimensions stated as immutable** — If constraints say "25x15 grid per chamber," future agents will refuse to create components of different sizes. Phrase as "Existing components use a 25x15 grid — new components may differ."

## Verification Checklist

- [ ] `docs/` directory exists
- [ ] `ROADMAP.md` initialized or updated with checkpoints
- [ ] `docs/File-Structure-Reference.md` generated from observed structure
- [ ] `docs/Project-Constraints.md` generated from inferred constraints
- [ ] `AGENTS.md` created with project-scoped governance (safety, quality, RIPER, constraints)
- [ ] Assumptions clearly labeled where evidence is incomplete
- [ ] Reviewable change summary presented before acceptance
- [ ] Existing `README.md` preserved (not overwritten)
- [ ] Governance constraints use "current state" language (not hard prohibitions)
- [ ] Safety rules explicitly allow normal feature work
