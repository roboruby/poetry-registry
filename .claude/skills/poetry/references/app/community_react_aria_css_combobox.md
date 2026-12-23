# community_react_aria_css_combobox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_combobox (`react_aria_css_combobox`)

Class: Community::ReactAriaCssCombobox::Component - BEM block `community-react_aria_css_combobox`.
- `allows_custom_value:` (boolean) - default false - Single only: typed text that matches no option is kept as the value (selected: may hold it).
- `description:` (string) - Help text under the field (hidden while an error shows).
- `disabled:` (boolean) - default false - Disables the input and the button.
- `error_message:` (string) - An error under the field; marks the field invalid.
- `items:` (any) - default [] - The options: { value:, label:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header.
- `label:` (string) - The visible field label, the input's accessible name.
- `name:` (string) - A form field name; the selection is submitted as hidden fields (name[] when multiple).
- `open:` (boolean) - default false - Server-renders the list open.
- `placeholder:` (string) - The input's placeholder.
- `query_param:` (string) - default "q" - The parameter src: receives the typed text in.
- `selected:` (list) - default "dynamic" - The selected values.
- `selection_mode:` (symbol) - one of single|multiple, default "single" - single or multiple.
- `src:` (string) - A URL answering JSON options for the typed text; the list then comes from the host, not items:.
- `value_placeholder:` (string) - default "No items selected" - Multiple only: what the selection line says while nothing is selected.
- PART `react-aria-css-combobox` - The root: the controller and the popper pair
- PART `react-aria-css-combobox-field` - The row holding the input and the button; the popup's anchor
- PART `react-aria-css-combobox-input` - The role=combobox text input; focus stays here while the highlight moves
- PART `react-aria-css-combobox-button` - The chevron FieldButton that opens the whole list
- PART `react-aria-css-combobox-value` - Multiple only: the line naming the selection | states: data-placeholder (nothing is selected)
- PART `react-aria-css-combobox-popover` - The popup (data-slot popover-content, so react-aria-css-popover styles it) | states: data-open (the popup is open); data-closed (the popup is closed or closing)
- PART `react-aria-css-combobox-list` - The role=listbox; aria-busy while src: options load
- PART `react-aria-css-combobox-section` - A role=group of options under a header
- PART `react-aria-css-combobox-header` - A section's header
- PART `react-aria-css-combobox-template` - src: only - the option the controller copies for each loaded option
- PART `react-aria-css-combobox-item` - One role=option | states: data-selected (the option is selected); data-focused (the option holds the highlight); data-disabled (the option cannot be picked); data-value (always - the option's value)
- PART `react-aria-css-combobox-fields` - The hidden fields that submit the selection under name:
- PART `react-aria-css-combobox-announcer` - A visually hidden polite log: how many options the open list shows as it filters, and the pick
- WIRING root: `community--react-aria-css-combobox` registers; values multiple, custom, src, query_param | `poetry--core--popper` registers; values side, align, side_offset
- WIRING field: `poetry--core--popper` targets anchor
- WIRING input: `community--react-aria-css-combobox` actions typed on input, keydown on keydown, blurred on focusout; targets input
- WIRING button: `community--react-aria-css-combobox` actions hold on mousedown, toggle on click; targets button
- WIRING popover: `community--react-aria-css-combobox` actions hold on mousedown; targets popover | `poetry--core--popper` targets content
- WIRING item: `community--react-aria-css-combobox` actions press on click, hover on pointermove
- WIRING announcer: `community--react-aria-css-combobox` targets announcer
- BEHAVIOR popper (on root) - Positions the panel against its anchor and keeps it inside the viewport.
- RULE: items: is an array of { value:, label:, disabled: } hashes; a { section:, items: [...] } hash groups options under a header.
- RULE: allows_custom_value: true (single mode) keeps typed text that matches no option; the text is the value.
- RULE: src: is a URL answering JSON [{ value:, label:, disabled: }] for ?q=<typed text>; the options then come from the host.
- RULE: Always pass label: (the visible field label) so the input has an accessible name.
- RULE: selection_mode: :multiple toggles picks and shows the selection under the field; selected: lists the selected values.
- RULE: Listen for community--react-aria-css-combobox:change (detail.values) or pass name: to submit the selection in a form.
