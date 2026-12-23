# community_assistant_ui_elements_tool_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_tool_group (`assistant_ui_elements_tool_group`)

Class: Community::AssistantUiElementsToolGroup::Component - BEM block `community-assistant_ui_elements_tool_group`.
- `id:` (string) - The root DOM id, for a Turbo Stream to target.
- `label:` (string) - required - The group's heading.
- `open:` (boolean) - default false - The list starts open.
- `toggle:` (boolean) - default true - The header opens and closes the list in the browser.
- `tools:` (any) - default [] - The calls, hashes {id:, name:, target:, state:, duration_ms:}.
- PART `assistant-ui-elements-tool-group` - The root | states: data-open=true|false (always)
- PART `assistant-ui-elements-tool-group-header` - The header (a button when toggle)
- PART `assistant-ui-elements-tool-group-chevron` - The chevron
- PART `assistant-ui-elements-tool-group-label` - The label
- PART `assistant-ui-elements-tool-group-summary` - The summary count
- PART `assistant-ui-elements-tool-group-status` - A call's status cell
- PART `assistant-ui-elements-tool-group-list` - The list of calls
- PART `assistant-ui-elements-tool-group-tool` - One call | states: data-state (running, done or failed)
- PART `assistant-ui-elements-tool-group-name` - A call's tool name
- PART `assistant-ui-elements-tool-group-target` - A call's target
- PART `assistant-ui-elements-tool-group-duration` - A call's duration
- WIRING root: `community--assistant-ui-elements-tool-group` registers; actions morphed on turbo:morph-element
- RULE: tools: is [{id:, name:, target:, state:, duration_ms:}], state "running" | "done" | "failed"; duration_ms may be nil.
- RULE: toggle: true (the original's onOpenChange given) makes the header a button the browser toggles and dispatches community--assistant-ui-elements-tool-group:toggle { open }; toggle: false renders a plain header and the list only when open.
- RULE: Re-render the group by its id as calls change state.
