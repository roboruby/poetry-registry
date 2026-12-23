# community_tool_ui_code_diff - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_code_diff (`tool_ui_code_diff`)

Class: Community::ToolUiCodeDiff::Component - BEM block `community-tool_ui_code_diff`.
- `diff_style:` (symbol) - one of unified|split, default "unified" - unified, or split for old and new side by side.
- `expanded:` (boolean) - default false - Opens a collapsible diff in full.
- `filename:` (string) - The file's name, shown after the language.
- `language:` (string) - default "text" - The language, for the header and highlighting (rouge in the host).
- `line_numbers:` (symbol) - one of visible|hidden, default "visible" - visible or hidden.
- `max_collapsed_lines:` (integer) - A diff longer than this opens clipped under a Show full diff toggle.
- `new_code:` (string) - The file after the change.
- `old_code:` (string) - The file before the change.
- `patch:` (string) - A unified diff, in place of old_code: and new_code:.
- PART `tool-ui-code-diff` - The root
- PART `tool-ui-code-diff-header` - The language, file name, line counts and copy button
- PART `tool-ui-code-diff-content` - The scrolling diff; clipped to 200px while collapsed | states: data-collapsed (on the root while a long diff is clipped)
- PART `tool-ui-code-diff-line` - One row of the diff (change: a split row with a side added or removed) | states: data-type=context|add|del|change|gap (always)
- PART `tool-ui-code-diff-word` - A stretch of a changed line that differs from the line it pairs with
- PART `tool-ui-code-diff-gap-count` - A fold's "N unmodified lines"
- PART `tool-ui-code-diff-expand` - A button that unfolds a fold of two files: its first hundred lines (start), its last (end) or all of it | states: data-expand=start|end|all (always)
- PART `tool-ui-code-diff-toggle` - Show full diff / Collapse
- WIRING root: `poetry--core--clipboard-text` registers; values text, message | `community--tool-ui-code-diff` (if interactive?) registers; values expanded
- WIRING copy_button: `poetry--core--clipboard-text` actions copy on click
- WIRING expand: `community--tool-ui-code-diff` actions expand on click
- WIRING toggle: `community--tool-ui-code-diff` actions toggle on click; targets toggle
- RULE: Pass either patch: (a unified diff) or old_code:/new_code:, never both.
- RULE: max_collapsed_lines: clips a longer diff under a Show full diff toggle; expanded: true opens it.
