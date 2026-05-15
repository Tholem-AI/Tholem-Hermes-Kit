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
- Don't use for incremental changes — this is for initial project setup or major re-initialization.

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
7. Propose placeholder population and generated-document changes with evidence.
8. Present a reviewable change summary before final acceptance.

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

## Common Pitfalls

1. **Silently overwriting README.md** — Always check if `README.md` exists before creating. Bootstrap should only create it when missing.
2. **Treating fallback defaults as facts** — Infer constraints are labeled as assumptions. Never present fallback versions as mandatory policy targets.
3. **Skipping the review gate** — Present a reviewable change summary before final acceptance. Never apply changes silently.
4. **Ignoring existing governance** — Do not overwrite existing governance decisions without explicit user approval.

## Verification Checklist

- [ ] `docs/` directory exists
- [ ] `ROADMAP.md` initialized or updated with checkpoints
- [ ] `docs/File-Structure-Reference.md` generated from observed structure
- [ ] `docs/Project-Constraints.md` generated from inferred constraints
- [ ] Assumptions clearly labeled where evidence is incomplete
- [ ] Reviewable change summary presented before acceptance
- [ ] Existing `README.md` preserved (not overwritten)
