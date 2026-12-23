# community_assistant_ui_elements_agent_plan - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_agent_plan (`assistant_ui_elements_agent_plan`)

Class: Community::AssistantUiElementsAgentPlan::Component - BEM block `community-assistant_ui_elements_agent_plan`.
- `active_index:` (integer) - default 0 - The number of finished steps; the step at this index is active.
- `steps:` (any) - default [] - Each a String or a { id:, label:, description: } hash (string or symbol keys).
- `title:` (string) - default "Plan" - The heading and the progress bar's label.
- PART `assistant-ui-elements-agent-plan` - The plan
- PART `assistant-ui-elements-agent-plan-step` - One step's row | states: data-state=done|active|pending (the step's state)
- RULE: steps: are Strings or { id:, label:, description: } hashes; active_index: counts the finished steps, so a value equal to the number of steps is a finished plan.
- RULE: The description shows only on the active step; the host changes active_index: and morphs.
