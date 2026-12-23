# community_assistant_ui_elements_model_selector - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_model_selector (`assistant_ui_elements_model_selector`)

Class: Community::AssistantUiElementsModelSelector::Component - BEM block `community-assistant_ui_elements_model_selector`.
- `align:` (symbol) - one of start|center|end, default "start" - The panel's alignment to the trigger: start, center or end.
- `effort:` (string) - The chosen effort id (low, medium, high or a custom one); kept across models.
- `effort_name:` (string) - default "effort" - The hidden effort input's name.
- `models:` (any) - default [] - The models offered: hashes {id:, name:, description:, icon:, disabled:, keywords:, efforts:}.
- `name:` (string) - default "model" - The hidden model input's name.
- `open:` (boolean) - default false - Server-renders the panel open.
- `searchable:` (boolean) - default false - Shows a search box over the model list.
- `size:` (symbol) - one of default|sm|lg, default "default" - The trigger's size: default, sm or lg.
- `url:` (string) - When given, every change submits a form with both inputs to this URL.
- `value:` (string) - The chosen model's id; the first model when absent.
- `variant:` (symbol) - one of outline|ghost|muted, default "outline" - The trigger's look: outline, ghost or muted.
- PART `assistant-ui-elements-model-selector` - The root around the hidden inputs and the popover
- PART `assistant-ui-elements-model-selector-trigger` - The combobox button (it wears the popover's popover-trigger slot) | states: data-variant, data-size
- PART `assistant-ui-elements-model-selector-value` - The chosen model's mark, name and effort in the trigger
- PART `assistant-ui-elements-model-selector-effort-radio` - One effort level | states: data-state=checked|unchecked
- PART `assistant-ui-elements-model-selector-effort` - The Thinking row of effort radios, hidden for a model without efforts
- WIRING root: `community--assistant-ui-elements-model-selector` registers; values value, effort, efforts; actions select on poetry:command:select
- RULE: models: is a list of hashes {id:, name:, description:, icon:, disabled:, keywords:, efforts:} (string keys work); efforts: true means Low/Med/High, or pass a list of {id:, name:}.
- RULE: icon: is a lucide name or html-safe markup such as assistant_ui_logos(provider: :claude, class: "size-4").
- RULE: Render it inside the composer form: the hidden inputs name: ("model") and effort_name: ("effort") carry the choice. Pass url: instead to post every change to that route on its own.
