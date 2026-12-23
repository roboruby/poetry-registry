# community_assistant_ui_elements_message_timing - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_message_timing (`assistant_ui_elements_message_timing`)

Class: Community::AssistantUiElementsMessageTiming::Component - BEM block `community-assistant_ui_elements_message_timing`.
- `stats:` (any) - default [] - Stats {label:, value:}, in order.
- `streaming:` (boolean) - default false - Whether the message is still streaming.
- PART `assistant-ui-elements-message-timing` - The row root
- PART `assistant-ui-elements-message-timing-stat` - One label and value
- PART `assistant-ui-elements-message-timing-label` - A stat's label
- PART `assistant-ui-elements-message-timing-value` - A stat's value
- RULE: stats: are hashes {label:, value:} of strings; empty renders the empty root.
- RULE: streaming: true gives the values the live accent; the server sets data-streaming and re-renders when streaming ends.
