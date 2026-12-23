# community_assistant_ui_markdown_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_markdown_text (`assistant_ui_markdown_text`)

Class: Community::AssistantUiMarkdownText::Component - BEM block `community-assistant_ui_markdown_text`.
- `part:` (any) - The text part, a hash with symbol or string keys.
- `text:` (string) - The Markdown, when there is no part.
- PART `assistant-ui-markdown-text` - The Markdown root; "part_<id>" when the part has an id | states: data-status=running|complete|error (the part's status)
- PART `assistant-ui-markdown-text-code-header` - The bar above a code block: language and Copy | states: data-copied=true (a beat after Copy)
- PART `assistant-ui-markdown-text-code-header-language` - The code block's language
- RULE: part: is a text part {id:, type: "text", text:, status:}, symbol or string keys; or pass text: alone.
- RULE: status "running" shows the streaming dot; the host streams by replacing part_<id> with the longer text.
