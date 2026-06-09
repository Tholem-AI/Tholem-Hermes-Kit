# File Search Protocol

To prevent errors, truncation, repeated failures, and token-wasting tool loops when using `search_files`:

- The `pattern` parameter is passed as a **regex** to ripgrep. Escape special characters for literal matches (e.g. `golem\.html`, `AGENTS\.md`, `\.py`).
- Always supply `file_glob` (e.g. `"*.py"`, `"*.md"`, `"*.html"`) to scope the search.
- Narrow with `path` (subdirectory preferred over root) rather than broad searches.
- Prefer `target="files"` or `output_mode="files_only"` for file discovery. Use content search only when matches + context are required.
- Set a low `limit` (20–50) to avoid noise and truncation.
- Explicitly avoid `.hermes/`, `.git/`, caches, `node_modules`, and large generated files by narrowing `path`.
- If `search_files` returns zero results, errors, or requires more than two calls on the same task, **immediately switch** to the terminal fallback:
  `terminal("rg --glob '!.hermes/**' --glob '!.git/**' 'pattern' -n --type py")` (adjust globs and type as needed).
- Do not enter retry loops with `search_files`. Change strategy (narrow scope or fallback) after the second failure.

This protocol applies to all agent sessions (research, planning, execution, review).

## When to Apply
Use this protocol during any discovery, cross-reference audit, structure inspection, or post-edit verification phase in RIPER work (especially kit hygiene / reference classification tasks under the special case section). 

It was formalized during 2026-06 full RIPER on the Tholem-Hermes-Kit itself when `search_files` repeatedly returned empty results on valid patterns inside SKILL.md, references/, and AGENTS.md files on WSL-mounted git-heavy trees. Terminal `rg` / `grep` + `read_file` (with offset/limit) + `ls`/`find` became the reliable parallel path.

## Integration with Kit Hygiene Guardrails
When performing kit hygiene:
- Every audit step that would use `search_files` for "stale cross-references", "old term removal", or "structure mapping" must follow this protocol.
- Record in the handoff that the protocol was followed (or note any deviation + justification).
- The explicit "general-purpose vs project-specific" classification lists must still be produced even when using terminal fallbacks for the underlying discovery.