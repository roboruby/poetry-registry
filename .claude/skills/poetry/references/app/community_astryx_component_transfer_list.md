# community_astryx_component_transfer_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_transfer_list (`astryx_component_transfer_list`)

Class: Community::AstryxComponentTransferList::Component - BEM block `community-astryx_component_transfer_list`.
- `available_empty_text:` (string) - Shown in an empty Available panel ("No available options").
- `available_label:` (string) - The Available panel's heading and name ("Available").
- `clear:` (boolean) - default false - Shows Clear, which removes every selected option that can move.
- `description:` (string) - Supporting text under the label, which also describes the control.
- `disabled:` (boolean) - default false - Moves nothing: every button, Clear, Add all and the search hold, and keep their tab stops.
- `empty_search_text:` (any) - Shown in a panel the search empties ("No results"); markup the host marks safe renders as it is.
- `id:` (string) - The root's DOM id (a command button's commandfor); every other id starts with it.
- `label:` (string) - required - Names the whole control; always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label for assistive technology only.
- `name:` (string) - The form name: the value posts as name[], after a blank name[], in its order.
- `options:` (any) - The catalog: hashes of value:, label:, description: (searched, not shown), group:, transfer_disabled: and disabled_message:.
- `row_attributes:` (any) - A proc given (option, side) whose hash of attributes lands on that row's <li>.
- `search:` (boolean) - default false - One search field that filters both panels by label, description and group.
- `search_label:` (string) - The search field's name ("Search <label>").
- `search_placeholder:` (string) - The search field's placeholder ("Search…").
- `select_all:` (boolean) - default false - Shows Add all, which adds every option that can move.
- `selected_empty_text:` (string) - Shown in an empty Selected panel ("No selected options").
- `selected_label:` (string) - The Selected panel's heading and name ("Selected").
- `trigger_label:` (string) - Inside a complex selector: what its trigger shows after Apply, %{count} the number selected; without it the trigger keeps its label.
- `value:` (any) - The selected values, in their order (an array).
- PART `astryx-component-transfer-list` - The role=group named by the label: heading, search, the two panels, the posted values and the live region | states: data-disabled (set when disabled: is)
- PART `astryx-component-transfer-list-heading` - The label and the description, 12px in
- PART `astryx-component-transfer-list-controls` - The search row, 12px of inset round the text input item
- PART `astryx-component-transfer-list-panels` - The two panels side by side, stacked under 40rem
- PART `astryx-component-transfer-list-panel` - A panel: a role=group named by its heading, focusable from script | states: data-side=selected|available (always)
- PART `astryx-component-transfer-list-panel-header` - A panel's heading with its Clear or Add all, ruled under
- PART `astryx-component-transfer-list-panel-body` - A panel's rows or its empty text, between the min and max block sizes (--transfer-list-panel-min-block-size, -max-)
- PART `astryx-component-transfer-list-rows` - Around a panel's list item list, hidden while no row shows | states: data-side=selected|available (always)
- PART `astryx-component-transfer-list-group` - An Available group's heading, a role=presentation row of the list
- PART `astryx-component-transfer-list-empty` - A panel's empty text, shown while no row shows | states: data-side=selected|available (always)
- PART `astryx-component-transfer-list-values` - With name:, the hidden name[] fields, a blank one first
- PART `astryx-component-transfer-list-live` - The polite region that says each move and the search count
- WIRING root: `community--astryx-component-transfer-list` registers; values value, options, words, name, disabled, trigger_label (if); actions press on click, search on community--astryx-component-text-input:change, command on command
- WIRING controls: `community--astryx-component-transfer-list` targets controls
- WIRING panel: `community--astryx-component-transfer-list` targets panel
- WIRING rows: `community--astryx-component-transfer-list` targets rows
- WIRING empty: `community--astryx-component-transfer-list` targets empty
- WIRING values: `community--astryx-component-transfer-list` targets values
- WIRING live: `community--astryx-component-transfer-list` targets live
- RULE: options: is the whole catalog, hashes of value:, label:, description:, group:, transfer_disabled:, disabled_message:; value: is the selected values in order, and values are unique.
- RULE: Listen for community--astryx-component-transfer-list:change (detail { value }) to act on a move; set the value with a button's command "--value" (value: the JSON array) or the value attribute.
- RULE: Give it name: to post the value as name[], in its order; a blank name[] comes first.
- RULE: Inside astryx_component_complex_selector, a footer control with **selector.apply_attributes commits the value; never wire your own Apply.
