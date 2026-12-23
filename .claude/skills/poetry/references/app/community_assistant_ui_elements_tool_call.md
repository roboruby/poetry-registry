# community_assistant_ui_elements_tool_call - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_tool_call (`assistant_ui_elements_tool_call`)

Class: Community::AssistantUiElementsToolCall::Component - BEM block `community-assistant_ui_elements_tool_call`.
- `active_label:` (string) - The label while running, e.g. "Reading file".
- `failed:` (boolean) - default false - The call failed: an X ends the line once it has stopped running.
- `id:` (string) - The root DOM id, for a Turbo Stream to target.
- `label:` (string) - The resting label, e.g. "Read file".
- `open:` (boolean) - default false - The panel starts open.
- `query:` (string) - default "" - The query or target shown in the chip.
- `request_text:` (string) - default "" - The request, shown in the panel.
- `result:` (string) - default "" - The result, shown in the panel.
- `running:` (boolean) - default false - The call is still running.
- PART `assistant-ui-elements-tool-call` - The root | states: data-running (true while running)
- PART `assistant-ui-elements-tool-call-trigger` - The disclosure button
- PART `assistant-ui-elements-tool-call-chevron` - The chevron
- PART `assistant-ui-elements-tool-call-label` - The swap label
- PART `assistant-ui-elements-tool-call-query` - The query chip
- PART `assistant-ui-elements-tool-call-check` - The completion check
- PART `assistant-ui-elements-tool-call-failed` - The X of a failed call
- PART `assistant-ui-elements-tool-call-panel` - The request and result field
- PART `assistant-ui-elements-tool-call-request` - The request text
- PART `assistant-ui-elements-tool-call-result` - The result text
- RULE: label: is the resting label, active_label: the one that shimmers while running: true.
- RULE: request_text: and result: are strings; result may be empty while running.
- RULE: failed: true ends a finished call with an X named Failed where the check would be; it shows nothing while running: is true.
- RULE: open: is the starting state only; the browser toggles it. Re-render by id: when running flips to false.
