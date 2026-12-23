# community_assistant_ui_elements_checkpoint_history - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_checkpoint_history (`assistant_ui_elements_checkpoint_history`)

Class: Community::AssistantUiElementsCheckpointHistory::Component - BEM block `community-assistant_ui_elements_checkpoint_history`.
- `checkpoints:` (any) - default [] - [{id:, label:, at:, files:}], oldest first.
- `current_id:` (string) - The id of the current checkpoint.
- `restore_url:` (string) - Where Restore posts; ":id" is replaced by the checkpoint's id. Without it no button is drawn.
- PART `assistant-ui-elements-checkpoint-history` - The list
- PART `assistant-ui-elements-checkpoint-history-title` - The heading
- PART `assistant-ui-elements-checkpoint-history-row` - One checkpoint | states: data-current=true|false (the row is the current checkpoint)
- PART `assistant-ui-elements-checkpoint-history-dot` - The marker dot
- PART `assistant-ui-elements-checkpoint-history-label` - The label
- PART `assistant-ui-elements-checkpoint-history-meta` - When and how many files
- PART `assistant-ui-elements-checkpoint-history-current` - The current marker
- PART `assistant-ui-elements-checkpoint-history-restore` - The Restore button
