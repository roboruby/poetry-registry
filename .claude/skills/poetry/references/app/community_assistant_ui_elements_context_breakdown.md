# community_assistant_ui_elements_context_breakdown - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_context_breakdown (`assistant_ui_elements_context_breakdown`)

Class: Community::AssistantUiElementsContextBreakdown::Component - BEM block `community-assistant_ui_elements_context_breakdown`.
- `limit:` (integer) - default 0 - The context window size, in tokens.
- `segments:` (any) - default [] - Segments: an array of { label:, tokens:, tint: nil } hashes.
- PART `assistant-ui-elements-context-breakdown` - The card
- PART `assistant-ui-elements-context-breakdown-total` - The used / limit figure | states: data-pressure=high (used above 85 percent of the limit)
- PART `assistant-ui-elements-context-breakdown-bar` - The stacked bar
- PART `assistant-ui-elements-context-breakdown-segment` - One segment's meter in the bar
- PART `assistant-ui-elements-context-breakdown-row` - One legend row
- PART `assistant-ui-elements-context-breakdown-headroom` - The headroom legend row
- RULE: segments: is an array of { label:, tokens:, tint: nil }; tint is a background class, nil takes bg-chart-1 to bg-chart-5 by position.
- RULE: limit: is the window size in tokens; the total warns above 85 percent.
