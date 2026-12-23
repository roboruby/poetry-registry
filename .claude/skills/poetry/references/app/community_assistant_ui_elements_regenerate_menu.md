# community_assistant_ui_elements_regenerate_menu - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_regenerate_menu (`assistant_ui_elements_regenerate_menu`)

Class: Community::AssistantUiElementsRegenerateMenu::Component - BEM block `community-assistant_ui_elements_regenerate_menu`.
- `current_id:` (string) - The id of the model in use; its row reads "current".
- `id:` (string) - The root DOM id.
- `open:` (boolean) - default false - The starting state of the panel.
- `options:` (any) - default [] - The models: hashes {id:, label:, detail:}.
- `pick_url:` (string) - Where the pick form posts option_id (the original's onPick); omit for display only.
- `toggle:` (boolean) - default true - Render the trigger (the original's onOpenChange); false renders the panel only when open.
- PART `assistant-ui-elements-regenerate-menu` - The root column
- PART `assistant-ui-elements-regenerate-menu-trigger` - The refresh button
- PART `assistant-ui-elements-regenerate-menu-panel` - The floating list
- PART `assistant-ui-elements-regenerate-menu-option` - One model row | states: data-option-id (the model's id); data-current (set on the model in use)
- PART `assistant-ui-elements-regenerate-menu-label` - The model's name
- PART `assistant-ui-elements-regenerate-menu-detail` - "current" or the model's detail
- RULE: options: is a list of {id:, label:, detail:}; current_id: shows "current" in place of that row's detail.
- RULE: open: is the starting state and the trigger flips it in the browser; toggle: false renders the panel only when open, with no trigger.
- RULE: pick_url: is where the pick form posts option_id; omit it for a display-only list.
