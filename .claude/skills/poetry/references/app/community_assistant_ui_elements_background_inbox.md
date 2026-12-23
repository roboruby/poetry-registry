# community_assistant_ui_elements_background_inbox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_background_inbox (`assistant_ui_elements_background_inbox`)

Class: Community::AssistantUiElementsBackgroundInbox::Component - BEM block `community-assistant_ui_elements_background_inbox`.
- `collect_url:` (string) - POST address for collecting a run, with :id standing for the run's id.
- `runs:` (any) - default [] - The runs, an array of hashes with string or symbol keys.
- PART `assistant-ui-elements-background-inbox` - The inbox root
- PART `assistant-ui-elements-background-inbox-header` - The title and the count
- PART `assistant-ui-elements-background-inbox-count` - The ready or in-flight count
- PART `assistant-ui-elements-background-inbox-row` - One run, a form when collect_url: is set | states: data-state=running|ready|failed (the run's state)
- PART `assistant-ui-elements-background-inbox-icon` - The state icon
- PART `assistant-ui-elements-background-inbox-title` - The run's title
- PART `assistant-ui-elements-background-inbox-summary` - The run's summary
- PART `assistant-ui-elements-background-inbox-elapsed` - The elapsed time
