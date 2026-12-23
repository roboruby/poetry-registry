# community_assistant_ui_elements_subagent_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_subagent_list (`assistant_ui_elements_subagent_list`)

Class: Community::AssistantUiElementsSubagentList::Component - BEM block `community-assistant_ui_elements_subagent_list`.
- `agents:` (any) - default [] - Subagents {name:, model:}, in order.
- `completed_count:` (integer) - default 0 - How many of the first agents are done.
- `id:` (string) - default nil - DOM id of the root.
- `progress:` (any) - default [] - Progress 0..100 per agent, by index.
- `show_summary:` (boolean) - default false - Show the summary card (needs summary_agent:).
- `summary_agent:` (any) - default nil - The summary agent {name:, model:}.
- PART `assistant-ui-elements-subagent-list` - The list root
- PART `assistant-ui-elements-subagent-list-agent` - One agent card (data-state done or running)
- PART `assistant-ui-elements-subagent-list-status-icon` - The check or spinner
- PART `assistant-ui-elements-subagent-list-name` - The agent name
- PART `assistant-ui-elements-subagent-list-model` - The model label
- PART `assistant-ui-elements-subagent-list-progress` - The progress track
- PART `assistant-ui-elements-subagent-list-progress-fill` - The progress fill
- PART `assistant-ui-elements-subagent-list-summary` - The summary card
- RULE: agents: and summary_agent: are hashes {name:, model:}; progress: is one 0..100 number per agent (a missing entry is 0).
- RULE: The first completed_count agents render done; re-render the list by its id: as agents finish.
