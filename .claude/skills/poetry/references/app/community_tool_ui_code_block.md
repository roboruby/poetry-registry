# community_tool_ui_code_block - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_code_block (`tool_ui_code_block`)

Class: Community::ToolUiCodeBlock::Component - BEM block `community-tool_ui_code_block`.
- `code:` (string) - required - The source text.
- `expanded:` (boolean) - default false - Opens a block past max_collapsed_lines whole; its toggle reads Collapse and still collapses it.
- `filename:` (string) - The file name shown beside the language.
- `highlight_lines:` (any) - 1-based line numbers to tint.
- `language:` (string) - default "text" - The lexer name; its display name heads the block.
- `line_numbers:` (string) - one of visible|hidden, default "visible" - visible or hidden.
- `max_collapsed_lines:` (integer) - Past this many lines the block opens collapsed with a Show all toggle.
- PART `tool-ui-code-block` - The root; data-collapsed is true or false when the block can collapse
- PART `tool-ui-code-block-language` - The language's display name in the header
- PART `tool-ui-code-block-filename` - The file name in the header
- PART `tool-ui-code-block-toggle` - Show all N lines / Collapse, below the code
- WIRING root: `community--tool-ui-code-block` registers
- WIRING toggle: `community--tool-ui-code-block` actions toggle on click; targets toggle
- RULE: code: is the snippet; language: a lexer name (typescript, python, ruby, ...); filename: shows beside it.
- RULE: max_collapsed_lines: opens a longer snippet collapsed with a Show all toggle; highlight_lines: are 1-based.
- RULE: expanded: true opens such a snippet whole, its toggle reading Collapse.
