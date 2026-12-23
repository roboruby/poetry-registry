# community_assistant_ui_elements_reasoning_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_reasoning_panel (`assistant_ui_elements_reasoning_panel`)

Class: Community::AssistantUiElementsReasoningPanel::Component - BEM block `community-assistant_ui_elements_reasoning_panel`.
- `elapsed:` (string) - Elapsed time shown beside "Thinking" while streaming.
- `id:` (string) - The root DOM id, for a Turbo Stream to target.
- `open:` (boolean) - default false - The panel starts open.
- `resting_label:` (string) - default "" - The label once streaming ends, e.g. "Thought for 12s".
- `steps:` (any) - default [] - The reasoning steps, hashes {title:, body:}.
- `streaming:` (boolean) - default false - The reasoning is still arriving.
- `visible_steps:` (integer) - default 0 - How many of the steps show.
- PART `assistant-ui-elements-reasoning-panel` - The root | states: data-streaming (set while streaming)
- PART `assistant-ui-elements-reasoning-panel-trigger` - The disclosure button
- PART `assistant-ui-elements-reasoning-panel-label` - The swap label
- PART `assistant-ui-elements-reasoning-panel-elapsed` - The elapsed time
- PART `assistant-ui-elements-reasoning-panel-chevron` - The chevron
- PART `assistant-ui-elements-reasoning-panel-steps` - The step list
- PART `assistant-ui-elements-reasoning-panel-step` - One step | states: data-active (the step being written)
- PART `assistant-ui-elements-reasoning-panel-dot` - The step's dot
- PART `assistant-ui-elements-reasoning-panel-title` - A step's title
- PART `assistant-ui-elements-reasoning-panel-body` - A step's body
- RULE: steps: is [{title:, body:}] (symbol or string keys); visible_steps: how many show. Re-render the panel by its id as visible_steps grows.
- RULE: streaming: true shimmers "Thinking" and pulses the last visible step; false shows resting_label:.
- RULE: open: is the starting state only; the browser toggles it.
