# community_assistant_ui_elements_agent_handoff - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_agent_handoff (`assistant_ui_elements_agent_handoff`)

Class: Community::AssistantUiElementsAgentHandoff::Component - BEM block `community-assistant_ui_elements_agent_handoff`.
- `carried:` (any) - default [] - Strings for what came along.
- `from:` (string) - required - The sending agent's name.
- `reason:` (string) - required - Why control moved.
- `settled:` (boolean) - default false - True once the receiving agent has taken over.
- `to:` (string) - required - The receiving agent's name.
- PART `assistant-ui-elements-agent-handoff` - The column holding the pills, the reason and the carried list | states: data-settled (true or false)
- PART `assistant-ui-elements-agent-handoff-from` - The sending agent's pill
- PART `assistant-ui-elements-agent-handoff-arrow` - The arrow between the pills
- PART `assistant-ui-elements-agent-handoff-to` - The receiving agent's pill
- PART `assistant-ui-elements-agent-handoff-reason` - The reason
- PART `assistant-ui-elements-agent-handoff-carried` - The carried-over list
- RULE: from: and to: are the two agents' display names, reason: one sentence; carried: is an array of strings.
- RULE: Re-render the same element with settled: true when the receiving agent has taken over.
