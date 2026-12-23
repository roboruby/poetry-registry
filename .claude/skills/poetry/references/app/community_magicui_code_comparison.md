# community_magicui_code_comparison - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_code_comparison (`magicui_code_comparison`)

Class: Community::MagicuiCodeComparison::Component - BEM block `community-magicui_code_comparison`.
- `after_code:` (string) - required - The code after the change, with optional notation comments.
- `before_code:` (string) - required - The code before the change, with optional notation comments.
- `filename:` (string) - required - The file name shown over both halves.
- `highlight_color:` (string) - Any CSS colour for [!code highlight] lines; a primary tint when omitted.
- `language:` (string) - default "text" - The lexer name ("typescript", "ruby", ...), as CodeBlock takes it.
- PART `magicui-code-comparison` - The bordered frame around both halves and the VS badge
- PART `magicui-code-comparison-grid` - The grid: one column, two from md up
- PART `magicui-code-comparison-panel` - One half: its header over its CodeBlock | states: data-side=before|after (always - which half); data-focus (a line in this half is marked [!code focus] - the others dim until hover or focus)
- PART `magicui-code-comparison-header` - A half's header: the file icon, the file name, before or after
- PART `magicui-code-comparison-badge` - The VS badge over the seam (md up)
- RULE: before_code: and after_code: take Shiki notation comments at a line's end: [!code ++], [!code --], [!code highlight], [!code focus], each with an optional :N line count; they are stripped from the display.
- RULE: Colours come from the theme: the syntax palette, success and destructive for diff lines; highlight_color: takes any CSS colour for highlighted lines.
