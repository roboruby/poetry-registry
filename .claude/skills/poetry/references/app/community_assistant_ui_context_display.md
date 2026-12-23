# community_assistant_ui_context_display - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_context_display (`assistant_ui_context_display`)

Class: Community::AssistantUiContextDisplay::Component - BEM block `community-assistant_ui_context_display`.
- `messages:` (any) - The thread's messages, oldest first, each { role:, metadata: }.
- `model_context_window:` (integer) - required - The model's context window, in tokens.
- `side:` (symbol) - default "top" - Where the tooltip opens: top, right, bottom or left.
- `usage:` (any) - Token usage hash; wins over messages.
- `variant:` (symbol) - default "ring" - The preset: ring, bar or text.
- PART `assistant-ui-context-display` - Documents the wrapper; the meter is the base component's own markup
- RULE: usage: wins; otherwise the newest assistant message in messages: whose metadata carries usage (metadata[:usage], then metadata[:custom][:usage], then the sum of metadata[:steps][i][:usage]) is read.
- RULE: Nothing renders when no usage is found.
