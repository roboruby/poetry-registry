# community_assistant_ui_message_timing - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_message_timing (`assistant_ui_message_timing`)

Class: Community::AssistantUiMessageTiming::Component - BEM block `community-assistant_ui_message_timing`.
- `open:` (boolean) - default false - Server-renders the tooltip open.
- `side:` (symbol) - one of top|right|bottom|left, default "right" - Where the tooltip opens: top, right, bottom or left.
- `timing:` (any) - The message's timing hash: first_token_time, total_stream_time (ms), tokens_per_second, total_chunks.
- PART `assistant-ui-message-timing` - The tooltip's root around the badge and its bubble, with no box of its own
- PART `message-timing-popover` - The tooltip bubble with the rows
- RULE: timing: is {first_token_time:, total_stream_time:, tokens_per_second:, total_chunks:} (ms, ms, float, integer); string keys work. Without total_stream_time nothing renders.
- RULE: First token and Speed rows show only when their values are present.
