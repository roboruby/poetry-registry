# community_assistant_ui_elements_shiki_highlighter - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_shiki_highlighter (`assistant_ui_elements_shiki_highlighter`)

Class: Community::AssistantUiElementsShikiHighlighter::Component - BEM block `community-assistant_ui_elements_shiki_highlighter`.
- `code:` (string) - required - The source text; leading and trailing whitespace is trimmed.
- `highlight_lines:` (any) - 1-based line positions to tint.
- `language:` (string) - default "text" - The lexer name, such as ruby or typescript; unknown names render plain.
- `streaming:` (boolean) - default false - Renders the code plain while it is still arriving, in the same container.
- PART `assistant-ui-elements-shiki-highlighter` - The root around the code block; data-streaming while plain
- RULE: Highlighting needs gem "rouge" in the host Gemfile; without it the code renders plain, same markup.
- RULE: code: is trimmed. highlight_lines: are 1-based. streaming: true renders plain text while the part is still arriving.
