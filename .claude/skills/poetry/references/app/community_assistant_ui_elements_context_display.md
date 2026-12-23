# community_assistant_ui_elements_context_display - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_context_display (`assistant_ui_elements_context_display`)

Class: Community::AssistantUiElementsContextDisplay::Component - BEM block `community-assistant_ui_elements_context_display`.
- `model_context_window:` (integer) - required - The model's context window, in tokens.
- `open:` (boolean) - default false - Server-renders the tooltip open.
- `side:` (symbol) - one of top|right|bottom|left, default "top" - Where the tooltip opens: top, right, bottom or left.
- `usage:` (any) - Token usage hash; nothing renders without it.
- `variant:` (symbol) - one of ring|bar|text, default "ring" - The preset: ring, bar or text.
- PART `assistant-ui-elements-context-display` - The tooltip's root around the trigger, with no box of its own
- PART `context-display-trigger` - The button that shows the meter | states: data-variant=ring|bar|text (always)
- PART `context-display-track` - The bar's track, in the trigger and in the tooltip
- PART `context-display-popover` - The tooltip body: percent full, bar and token rows
- RULE: usage: is { total_tokens:, input_tokens:, cached_input_tokens:, output_tokens:, reasoning_tokens: }; the bar is the provider's total against model_context_window:.
- RULE: Nothing renders when usage is nil or empty, so it is safe to place before the first reply.
