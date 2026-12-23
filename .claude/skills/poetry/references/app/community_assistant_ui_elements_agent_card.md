# community_assistant_ui_elements_agent_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_agent_card (`assistant_ui_elements_agent_card`)

Class: Community::AssistantUiElementsAgentCard::Component - BEM block `community-assistant_ui_elements_agent_card`.
- `connect_url:` (string) - The route the Connect button posts to.
- `connected:` (boolean) - default false - Shows the disabled Connected button.
- `description:` (string) - required - A sentence on what the agent does.
- `endpoint:` (string) - required - The agent's endpoint, shown as text.
- `model:` (string) - required - The model the agent uses.
- `name:` (string) - required - The agent's name.
- `provider:` (string) - required - Who runs the agent.
- `skills:` (any) - default [] - List of { name:, description: }.
- `version:` (string) - required - The agent's version, shown as v<version>.
- PART `assistant-ui-elements-agent-card` - The card
- PART `assistant-ui-elements-agent-card-icon` - The bot icon tile
- PART `assistant-ui-elements-agent-card-skill` - One skill row: a name chip and its description
- PART `assistant-ui-elements-agent-card-connect` - The Connect or Connected button | states: data-connected=true (connected)
- RULE: skills: is a list of { name:, description: }, string or symbol keys. connected: true shows the disabled Connected button.
- RULE: connect_url: is the route Connect posts to; without it Connect renders as a plain button with no form.
