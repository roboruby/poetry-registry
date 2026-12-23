# community_assistant_ui_elements_thinking_indicator - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_thinking_indicator (`assistant_ui_elements_thinking_indicator`)

Class: Community::AssistantUiElementsThinkingIndicator::Component - BEM block `community-assistant_ui_elements_thinking_indicator`.
- `elapsed:` (any) - default nil - Elapsed time text ("4s"); nil hides it.
- `id:` (string) - default nil - DOM id of the root, for Turbo Stream replacement.
- `label:` (string) - What the agent is doing right now.
- PART `assistant-ui-elements-thinking-indicator` - The status line
- PART `assistant-ui-elements-thinking-indicator-dot` - The pulsing dot
- PART `assistant-ui-elements-thinking-indicator-elapsed` - The elapsed time
- RULE: elapsed: nil renders no time; an empty string still renders the (empty) span.
- RULE: To change the label, replace the whole indicator by its id so the entrance replays.
