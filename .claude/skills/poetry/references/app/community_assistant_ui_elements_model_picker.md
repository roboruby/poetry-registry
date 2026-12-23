# community_assistant_ui_elements_model_picker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_model_picker (`assistant_ui_elements_model_picker`)

Class: Community::AssistantUiElementsModelPicker::Component - BEM block `community-assistant_ui_elements_model_picker`.
- `models:` (any) - default [] - Pickable models {id:, name:, family:, context:, price:, capabilities:}.
- `select_url:` (string) - default nil - POST target for choosing a model; absent makes the picker read-only.
- `selected_id:` (string) - default nil - The id of the selected model.
- PART `assistant-ui-elements-model-picker` - The picker root
- PART `assistant-ui-elements-model-picker-family` - One family group
- PART `assistant-ui-elements-model-picker-family-label` - A family heading
- PART `assistant-ui-elements-model-picker-row` - One model row (data-model-id)
- PART `assistant-ui-elements-model-picker-check` - The selected check
- PART `assistant-ui-elements-model-picker-name` - The model name
- PART `assistant-ui-elements-model-picker-capability` - A capability chip
- PART `assistant-ui-elements-model-picker-context` - The context size
- PART `assistant-ui-elements-model-picker-price` - The price
- RULE: models: are hashes {id:, name:, family:, context:, price:, capabilities: []}; families appear in first-seen order.
- RULE: select_url: absent renders read-only rows (aria-current on the selected); present, each row posts a hidden model_id and the host re-renders the picker.
