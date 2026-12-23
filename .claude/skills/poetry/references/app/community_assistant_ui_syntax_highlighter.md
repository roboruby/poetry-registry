# community_assistant_ui_syntax_highlighter - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_syntax_highlighter (`assistant_ui_syntax_highlighter`)

Class: Community::AssistantUiSyntaxHighlighter::Component - BEM block `community-assistant_ui_syntax_highlighter`.
- `code:` (string) - required - The source text; leading and trailing blank lines are trimmed.
- `language:` (string) - default "text" - The fence language. js, jsx, ts, tsx and python are coloured; anything else is plain.
- PART `assistant-ui-syntax-highlighter` - The root around the code block
- RULE: Highlighting needs gem "rouge" in the host Gemfile; without it the code renders plain, same markup.
- RULE: Only js, jsx, ts, tsx and python are coloured, as in the original; every other language renders plain.
