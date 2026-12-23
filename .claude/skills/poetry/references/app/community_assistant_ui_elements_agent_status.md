# community_assistant_ui_elements_agent_status - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_agent_status (`assistant_ui_elements_agent_status`)

Class: Community::AssistantUiElementsAgentStatus::Component - BEM block `community-assistant_ui_elements_agent_status`.
- `elapsed:` (string) - Elapsed time text, such as "0:12"; hidden when done or failed.
- `label:` (string) - required - What the agent is doing.
- `state:` (string) - default "working" - working, waiting, done or failed.
Slots: trailing (Replaces the default trailing icon; the spot keeps aria-hidden.).
- PART `assistant-ui-elements-agent-status` - The pill root | states: data-state=working|waiting|done|failed (the agent's state)
- PART `assistant-ui-elements-agent-status-icon` - The state icon: pulsing dot, ring, check or x
- PART `assistant-ui-elements-agent-status-label` - The label; a new one fades and blurs in
- PART `assistant-ui-elements-agent-status-elapsed` - The elapsed time, while working or waiting
- PART `assistant-ui-elements-agent-status-trailing` - The trailing spot, aria-hidden
- RULE: state: is a plain string: working, waiting, done or failed; it lands on data-state of the root.
- RULE: elapsed: is shown while working or waiting and hidden once done or failed.
- RULE: The trailing slot replaces the default pause (working, waiting) or rotate-ccw (done, failed) icon; the spot stays aria-hidden.
