# Writing Permissive Governance

## Core principle

Governance documents describe current state and guard against high-impact changes. They must NOT block normal development work.

## AGENTS.md safety rules — allow by default, block only architecture

**Bad** (blocks all code changes):
> "Do not modify golem.html without user approval for structural changes."

**Good** (allows normal work, blocks architecture):
> "Do not modify golem.html for architectural changes (splitting files, changing module system, refactoring game loop) without user approval. Normal feature work, bug fixes, and chamber edits are allowed."

Rule: every safety constraint must have an explicit allow clause for normal development.

## Project constraints — describe state, not prohibition

**Bad** (hard rule):
> "Canvas: 800x480 pixels, 32x32 tiles, 25x15 grid per chamber."

**Good** (current state + permission to differ):
> "Current canvas: 800x480 pixels, 32x32 tiles. Existing chambers use a 25x15 grid — new chambers or UI overlays may differ."

**Bad** (prohibition):
> "12 tile types (AIR through PUSH_SPAWN). Adding new tile types requires approval."

**Good** (current state + governance referral):
> "Current tile set: 12 types (AIR through PUSH_SPAWN). Adding new tile types requires approval via governance rule 1."

Rule: use "Current [X]: [value]" language. Use "via governance rule 1" instead of repeating "requires approval."

## Design constraints — scope to existing components

**Bad** (blocks all new design):
> "4-glyph sequential progression chain. Do not break the grant-then-use pattern."

**Good** (protects existing, allows extension):
> "Existing progression: 4-glyph grant-then-use chain across chambers 0-4. New chambers or abilities should maintain or extend this pattern — do not break existing chambers."

Rule: protect what exists; allow extension. Never use "do not break [pattern]" without scoping it to existing components.

## Assumptions — describe as observations, not rules

**Bad** (reads as a mandate):
> "No external assets — all visuals are procedurally drawn. Adding image/sprite assets requires approval."

**Good** (reads as a current-state observation):
> "No external assets — all visuals are currently procedurally drawn (Canvas 2D primitives). Adding image/sprite assets would change the asset model."

Rule: state what IS, not what MUST NOT be. The "requires approval" language is redundant when governance rule 1 already exists.

## Runtime constraints — label as current state

Use "(Current State)" section headers and "(existing [components])" qualifiers:

> "Grid dimensions: 25 columns x 15 rows (existing chambers)"

This prevents agents from treating these as universal requirements for new components.

## Verification after bootstrap

After creating governance docs, review against common development scenarios:

1. Can the agent add new features without hitting a prohibition?
2. Can the agent create new components of different sizes/patterns?
3. Can the agent fix bugs without triggering an approval gate?
4. Can the agent add new asset types (audio, images, fonts)?
5. Do constraints use "current" language or hard prohibition?

If any answer is "no" or "hard prohibition," rewrite the constraint.
