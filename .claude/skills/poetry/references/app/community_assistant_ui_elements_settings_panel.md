# community_assistant_ui_elements_settings_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_settings_panel (`assistant_ui_elements_settings_panel`)

Class: Community::AssistantUiElementsSettingsPanel::Component - BEM block `community-assistant_ui_elements_settings_panel`.
- `id:` (string) - default nil - DOM id of the root.
- `model:` (string) - default nil - The current model.
- `model_url:` (string) - default nil - POST target for choosing a model.
- `models:` (any) - default [] - Model names.
- `system_prompt:` (string) - default "" - The system prompt text.
- `system_prompt_url:` (string) - default nil - POST target for the edited prompt, sent when the field is left.
- `temperature:` (float) - default 0.0 - Temperature, clamped to 0..2.
- `temperature_url:` (string) - default nil - POST target for the temperature, sent when the slider is released.
- `toggle_url:` (string) - default nil - POST target for flipping a switch (field key).
- `toggles:` (any) - default [] - Switches {key:, label:, detail:, on:}.
- PART `assistant-ui-elements-settings-panel` - The root
- PART `assistant-ui-elements-settings-panel-models` - The model pill row
- PART `assistant-ui-elements-settings-panel-model` - One model (aria-pressed or aria-current marks the chosen one)
- PART `assistant-ui-elements-settings-panel-system-prompt` - The prompt textarea
- PART `assistant-ui-elements-settings-panel-temperature` - The temperature slider
- PART `assistant-ui-elements-settings-panel-temperature-value` - The temperature readout
- PART `assistant-ui-elements-settings-panel-toggles` - The switch list
- PART `assistant-ui-elements-settings-panel-toggle` - One switch row
- PART `assistant-ui-elements-settings-panel-switch` - The switch (aria-checked is its state)
- PART `assistant-ui-elements-settings-panel-knob` - The switch knob
- WIRING root: `community--assistant-ui-elements-settings-panel` registers
- RULE: toggles: are hashes {key:, label:, detail:, on:}; temperature clamps to 0..2 and shows one decimal.
- RULE: Each *_url: (model, system_prompt, temperature, toggle) makes that control a POST form (fields model, system_prompt, temperature, key); absent, the control is display-only.
