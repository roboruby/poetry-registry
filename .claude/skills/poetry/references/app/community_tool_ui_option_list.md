# community_tool_ui_option_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_option_list (`tool_ui_option_list`)

Class: Community::ToolUiOptionList::Component - BEM block `community-tool_ui_option_list`.
- `actions:` (any) - The buttons in place of Clear and Confirm: { id:, label:, variant:, confirm_label:, shortcut:, icon:, disabled:, loading: } hashes. id cancel clears and id confirm confirms; a confirm_label: asks for a second press.
- `align:` (symbol) - one of left|center|right, default "right" - Where the buttons sit from the sm container width up: left, center or right.
- `choice:` (any) - The confirmed id (or ids): renders the receipt instead of the list.
- `clear_label:` (string) - default "Clear" - The clear button's text.
- `confirm_label:` (string) - default "Confirm" - The confirm button's text; a multi list adds the count.
- `confirm_timeout:` (integer) - default 3000 - How long, in milliseconds, a button with confirm_label: waits for its second press.
- `default_value:` (any) - The id (or ids) selected on first render.
- `items:` (any) - default [] - The options as a list of { id:, label:, description:, icon:, disabled: } hashes.
- `max_selections:` (integer) - The most options a multi list accepts; the rest lock once reached.
- `min_selections:` (integer) - default 1 - The fewest options Confirm accepts.
- `selection_mode:` (symbol) - one of multi|single, default "multi" - multi or single.
- PART `tool-ui-option-list` - The root holding the list and its receipt
- PART `tool-ui-option-list-list` - The interactive list: the options and the Clear and Confirm buttons
- PART `tool-ui-option-list-option` - One option row (role=option), aria-selected when chosen
- PART `tool-ui-option-list-receipt` - The confirmed selection shown once Confirm is pressed
- WIRING root: `community--tool-ui-option-list` registers; values mode, max, min, label, confirm_timeout; actions escape on keydown@window
- WIRING list: `community--tool-ui-option-list` targets list
- WIRING listbox: `community--tool-ui-option-list` actions key on keydown
- WIRING option: `community--tool-ui-option-list` actions toggle on click, focused on focus; targets option
- WIRING button: `community--tool-ui-option-list` actions run on click; targets button
- WIRING receipt: `community--tool-ui-option-list` targets receipt
- WIRING row: `community--tool-ui-option-list` targets row
- RULE: items: is a list of { id:, label:, description:, icon:, disabled: } hashes; icon: is a lucide name.
- RULE: Clear and Confirm only dispatch community--tool-ui-option-list:cancel and :confirm with { value }; the host page posts the choice.
- RULE: Render with choice: (an id, or a list of ids) to show the confirmed receipt from the server.
- RULE: actions: replaces Clear and Confirm with { id:, label:, variant:, confirm_label:, shortcut:, icon:, disabled:, loading: } hashes; id cancel clears and id confirm confirms, any other id only dispatches :action with { id, value }.
