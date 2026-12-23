# community_assistant_ui_elements_trace_waterfall - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_trace_waterfall (`assistant_ui_elements_trace_waterfall`)

Class: Community::AssistantUiElementsTraceWaterfall::Component - BEM block `community-assistant_ui_elements_trace_waterfall`.
- `id:` (string) - default nil - DOM id of the root.
- `spans:` (any) - default [] - Spans {id:, name:, depth:, start_ms:, duration_ms:, status:}.
- `total_ms:` (integer) - default 0 - Length of the time axis in milliseconds.
- `visible_count:` (integer) - default 0 - How many spans show.
- PART `assistant-ui-elements-trace-waterfall` - The trace root
- PART `assistant-ui-elements-trace-waterfall-total` - The total time
- PART `assistant-ui-elements-trace-waterfall-span` - One span row
- PART `assistant-ui-elements-trace-waterfall-name` - A span's name
- PART `assistant-ui-elements-trace-waterfall-track` - A span's track
- PART `assistant-ui-elements-trace-waterfall-bar` - A span's bar
- PART `assistant-ui-elements-trace-waterfall-duration` - A span's duration
- RULE: spans: are hashes {id:, name:, depth:, start_ms:, duration_ms:, status:}; status is running, completed or failed.
- RULE: visible_count: shows the first N spans; the host raises it (replacing the root by id:) to reveal more.
