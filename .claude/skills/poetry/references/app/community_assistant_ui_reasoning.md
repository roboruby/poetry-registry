# community_assistant_ui_reasoning - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_reasoning (`assistant_ui_reasoning`)

Class: Community::AssistantUiReasoning::Component - BEM block `community-assistant_ui_reasoning`.
- `end_index:` (integer) - The group's last part index (inclusive); defaults to the last part.
- `message:` (any) - required - The assistant message, a hash with symbol or string keys.
- `open:` (boolean) - default false - The panel's resting state once streaming ends.
- `start_index:` (integer) - default 0 - The group's first part index in message parts (inclusive).
- `variant:` (string) - default "outline" - outline, ghost or muted (the panel's variants).
- PART `assistant-ui-reasoning` - The group wrapper; holds the reasoning panel
- PART `assistant-ui-reasoning-text` - One part's Markdown inside the panel
- WIRING root: `community--assistant-ui-reasoning` registers; actions lock on click
- RULE: message: is {id:, role:, parts:, status:}, symbol or string keys; start_index:/end_index: bound the group (inclusive, default every part); only parts with type "reasoning" in that range are drawn.
- RULE: Streaming is the message's status "running" and a part in the range with status "running"; the server flips both.
- RULE: variant: and open: pass through to the reasoning panel.
