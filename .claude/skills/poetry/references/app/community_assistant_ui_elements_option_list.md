# community_assistant_ui_elements_option_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_option_list (`assistant_ui_elements_option_list`)

Class: Community::AssistantUiElementsOptionList::Component - BEM block `community-assistant_ui_elements_option_list`.
- `choice:` (any) - The committed answer (ids); renders the receipt.
- `confirm_label:` (string) - default "Confirm"
- `confirm_url:` (string) - Where the answer posts as ids[]; without it the list only displays.
- `default_value:` (any) - default [] - Ids selected at the start.
- `error:` (string) - Why the last answer was rejected, shown under the options.
- `max_selections:` (any) - The most options a multiple selection may hold (default: all).
- `min_selections:` (any) - default 1 - The fewest options a multiple selection confirms with.
- `options:` (any) - default [] - Rows of [{id:, label:, description:, disabled:}].
- `selection_mode:` (string) - one of single|multiple, default "single" - single (picking commits) or multiple (checkboxes and a confirm).
- PART `assistant-ui-elements-option-list` - The list | states: data-state=receipt|open|pending (receipt, open or pending (display has none))
- PART `assistant-ui-elements-option-list-option` - One option (data-option-id, data-selected)
- PART `assistant-ui-elements-option-list-checkbox` - A multiple option's checkbox square
- PART `assistant-ui-elements-option-list-spinner` - The pending spinner
- PART `assistant-ui-elements-option-list-label` - An option's label
- PART `assistant-ui-elements-option-list-description` - An option's description
- PART `assistant-ui-elements-option-list-count` - The multiple selection's count
- PART `assistant-ui-elements-option-list-confirm` - The confirm button
- PART `assistant-ui-elements-option-list-error` - The rejected answer's message (role alert)
- PART `assistant-ui-elements-option-list-empty` - The receipt's Nothing selected
- WIRING root: `community--assistant-ui-elements-option-list` registers; values mode, min, max; actions morphed on turbo:morph-element, ended on turbo:submit-end
- RULE: options: is [{id:, label:, description:, disabled:}]; ids are compared as strings.
- RULE: choice: (an array of ids) renders the receipt; confirm_url: renders the open list; neither renders a plain list.
- RULE: The open list posts ids[] to confirm_url; answer with a Turbo Stream replacing the list by its id: with choice: on success or error: on a rejected answer.
