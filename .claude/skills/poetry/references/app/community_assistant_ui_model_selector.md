# community_assistant_ui_model_selector - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_model_selector (`assistant_ui_model_selector`)

Class: Community::AssistantUiModelSelector::Component - BEM block `community-assistant_ui_model_selector`.
- `align:` (symbol) - default "start" - The panel's alignment to the trigger: start, center or end.
- `effort:` (string) - The chosen reasoning effort id.
- `models:` (any) - default [] - The models offered: hashes {id:, name:, description:, icon:, disabled:, keywords:, efforts:}.
- `searchable:` (boolean) - default false - Shows a search box over the model list.
- `size:` (symbol) - default "default" - The trigger's size: default, sm or lg.
- `value:` (string) - The chosen model's id; the first model when absent.
- `variant:` (symbol) - default "outline" - The trigger's look: outline, ghost or muted.
- PART `assistant-ui-model-selector` - The merged model selector's root, carrying the hidden model_name and reasoning_effort inputs
- RULE: Render it inside the composer's form: the hidden inputs model_name and reasoning_effort ride the next send.
- RULE: models: are hashes {id:, name:, description:, icon:, disabled:, keywords:, efforts:}; see assistant_ui_elements_model_selector.
