# Tool and Execution Patterns During Kit Hygiene (2026-06-08)

Observed while executing full RIPER (research → planner → executor → reviewer → documentation-maintainer + roadmap-updater) on the Tholem-Hermes-Kit itself for reference classification and canonical relocation.

## search_files discovery limitations
- Frequently returns empty results (total_count: 0 or no matches) for valid content searches inside SKILL.md, references/ mentions, AGENTS.md, structure keywords, even when using `path`, `file_glob`, `context`, or exact phrases.
- Common triggers: external WSL mounts (`/mnt/e/...`), git-heavy directories (`.git/`), `.hermes/` state, or kit trees with many subdirs.
- **Required pattern for kit hygiene / large-repo audits**:
  - Use `search_files` only for quick initial scans if it succeeds.
  - **Always parallel with terminal equivalents** for reliable discovery, cross-reference audits (`grep -rn 'OLD_REF' --include='*.md' /full/kit/path`), structure (`find ... -name '*.md' | ...`), and post-edit verification.
  - Terminal commands used successfully: `grep -rn`, `find /path -path '*/.git' -prune -o -print`, `ls -R`, combined with `read_file` (offset/limit) for targeted content.
- Never conclude "no stale references" or "no mentions" from search_files alone; re-verify with terminal before closing hygiene.

## patch tool recovery during SKILL.md / reference edits
- Common failures when editing SKILL.md or moved ref files:
  - "path required" or XML parse errors in the function call.
  - When `old_string` is taken from `read_file` output, the patch injects literal "LINE|CONTENT|" prefixes.
- **Workaround sequence**:
  1. Try `patch` (mode='replace' or 'patch') with short, unique, clean strings from the actual file content.
  2. On any error, immediately fall back to `terminal` with `sed -i 's|exact-old-string|exact-new-string|g' full/path/to/file`.
  3. After every edit (successful patch or sed): run `grep -n 'new-string' file`, `read_file` (small offset around the change), and re-execute the plan's validation gates (ls for presence/absence, grep for link forms, read snippets).
- Prefer patch for clean unique matches; treat sed as documented, auditable recovery. Always capture the before/after in handoff evidence.

## Plan / artifact location and condensation
- Detailed plans, handoffs, and execution evidence reliably land in `~/.hermes/plans/` (Hermes-managed location, not inside the kit tree).
- For kit self-reference: create or update a minimal `ROADMAP.md` in the kit root as the condensed active checkpoint (per roadmap-updater + documentation-maintainer lifecycle rules). Append notes to existing root cleanup plans if present. Update `docs/README.md` and `README.md` with "Lifecycle and Tracking" sections pointing to the ROADMAP + the .hermes plans for details.
- Do not duplicate tracking systems inside the kit.

## Classification and handoff reinforcement (kit hygiene specific)
- Every handoff produced by research-agent, planner-agent, executor-agent, and reviewer-agent (plus the close) **must** contain the explicit lists:
  ```
  **GENERAL-PURPOSE (commit to canonical `skills/references/` for github share):**
  - list of 6...
  **PROJECT-SPECIFIC / NARROW (untouched per guardrails; stay in original `skills/*/references/` locations):**
  - list of 9...
  ```
- This was required by the special case guardrail and was executed successfully across all delegated phases in this session. Include the lists even in intermediate handoffs.

These patterns keep future kit hygiene sessions (under full RIPER or direct) efficient and compliant with the target library shape (class-level SKILL.md + references/ for session detail).

See also `hermes-agent-skill-authoring` for the broader authoring and bloat-extraction rules that this hygiene followed.