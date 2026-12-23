# community_assistant_ui_tool_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_tool_group (`assistant_ui_tool_group`)

Class: Community::AssistantUiToolGroup::Component - BEM block `community-assistant_ui_tool_group`.
- `active:` (boolean) - default false - A call is running: the loader spins and the label shimmers.
- `count:` (integer) - required - How many tool calls the group holds.
- `id:` (string) - DOM id for a Turbo Stream replace.
- `label:` (string) - The trigger's words, in place of 'N tool calls'.
- `open:` (boolean) - default false - Starts expanded.
- `variant:` (symbol) - one of outline|ghost|muted, default "outline" - The look: outline, ghost or muted.
- PART `assistant-ui-tool-group` - The group root, carrying data-variant and data-status
- PART `assistant-ui-tool-group-trigger` - The disclosure button
- PART `assistant-ui-tool-group-label` - The 'N tool calls' label
- PART `assistant-ui-tool-group-content` - The panel's inner column holding the cards
- RULE: count: is the number of tool calls the block holds; the label reads '1 tool call' or 'N tool calls', or label: when one is passed.
- RULE: active: true while a call runs (spinner, shimmering label, data-status=running); the host flips it with a Turbo Stream replace of the element with id:.
- RULE: The block is the group's tool-call cards; each direct child fades in when the panel opens.
