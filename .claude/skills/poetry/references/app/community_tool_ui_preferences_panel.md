# community_tool_ui_preferences_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_preferences_panel (`tool_ui_preferences_panel`)

Class: Community::ToolUiPreferencesPanel::Component - BEM block `community-tool_ui_preferences_panel`.
- `actions:` (any) - A list of { id:, label:, variant:, disabled:, loading: } hashes; default Cancel and Save Changes.
- `align:` (symbol) - one of left|center|right, default "right" - left, center or right: where the actions sit.
- `choice:` (any) - A hash of item id to the saved value: renders the read-only receipt.
- `error:` (any) - With choice:, a hash of item id to an error message.
- `sections:` (any) - default [] - A list of { heading:, items: } hashes; see the agent rules for an item.
- `title:` (string) - The heading over the panel.
- PART `tool-ui-preferences-panel` - The article holding the card and its actions (or the receipt)
- PART `tool-ui-preferences-panel-row` - One preference: its label and description beside its control or saved value
- PART `tool-ui-preferences-panel-actions` - The action buttons under the card
- WIRING root: `community--tool-ui-preferences-panel` registers (if interactive?); values initial (if interactive?); actions refresh on poetry:switch:change/poetry:toggle-group:change/poetry:select:change/turbo:morph-element (if interactive?)
- WIRING action: `community--tool-ui-preferences-panel` actions run on click
- WIRING save: `community--tool-ui-preferences-panel` actions run on click; targets save
- RULE: sections: is a list of { heading:, items: [...] }; an item is { id:, type: switch|toggle|select, label:, description: }.
- RULE: A switch takes default_checked:; a toggle takes options: [{ value:, label: }] and default_value:; a select takes select_options: [{ value:, label: }] and default_selected:.
- RULE: Actions only dispatch community--tool-ui-preferences-panel:action with { id, value }; the host page saves, and passes its promise to event.detail.waitUntil to show the button's spinner until the save settles.
