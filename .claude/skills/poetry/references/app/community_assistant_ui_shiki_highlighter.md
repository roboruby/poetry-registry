# community_assistant_ui_shiki_highlighter - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_shiki_highlighter (`assistant_ui_shiki_highlighter`)

Class: Community::AssistantUiShikiHighlighter::Component - BEM block `community-assistant_ui_shiki_highlighter`.
- `code:` (string) - default "" - The fence source, without the ``` lines.
- `highlight_lines:` (any) - 1-based line positions to tint.
- `language:` (string) - default "text" - The lexer name, such as ruby or typescript.
- `part:` (any) - The message part the fence sits in; its status decides whether the code is still streaming.
- PART `assistant-ui-shiki-highlighter` - The root (the base highlighter's root keeps its assistant-ui-elements-shiki-highlighter names)
- RULE: code: is the fence source without the ``` lines; language: is its info string.
- RULE: part: is the message part holding the fence; status "running" renders plain, anything else (or no part) highlighted.
