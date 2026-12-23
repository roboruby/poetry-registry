# community_react_aria_css_listbox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_listbox (`react_aria_css_listbox`)

Class: Community::ReactAriaCssListbox::Component - BEM block `community-react_aria_css_listbox`.
- `variant:` (symbol) - one of default|dropdown, default "default", required - :default is the bordered stand-alone list; :dropdown the borderless list with check marks for a popover.
- `actions:` (boolean) - default false - Every item acts: Enter, or a press while nothing is selected, dispatches the action event.
- `empty_text:` (string) - default "No results." - What an empty list says.
- `items:` (any) - default [] - The options: { value:, label:, description:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header.
- `label:` (string) - The listbox's accessible name.
- `layout:` (symbol) - one of stack|grid, default "stack" - stack (one item after another) or grid (two columns, or two rows when horizontal). Default variant only.
- `load_more:` (boolean) - default false - Ends the list with a sentinel that dispatches the load-more event as it nears view, showing the spinner until options arrive.
- `loading:` (boolean) - default false - Shows the load-more spinner after the last item.
- `name:` (string) - A form field name; the selection is submitted as hidden fields (name[] when multiple).
- `orientation:` (symbol) - one of vertical|horizontal, default "vertical" - vertical or horizontal: the stack's direction, or the grid's flow. Default variant only.
- `selected:` (list) - default "dynamic" - The selected values.
- `selection_mode:` (symbol) - one of none|single|multiple, default "none" - none, single or multiple.
- PART `react-aria-css-listbox` - The role=listbox root - selection, typeahead and roving focus ride here | states: data-variant=default|dropdown (always); data-layout=stack|grid (always); data-empty (the list has no items)
- PART `react-aria-css-listbox-section` - A role=group of items under a header
- PART `react-aria-css-listbox-header` - A section's sticky header
- PART `react-aria-css-listbox-item` - One role=option (an a element when it has href:) | states: data-selected (the item is selected (controller-written with aria-selected)); data-disabled (the item cannot be focused or selected); data-value (always - the item's value)
- PART `react-aria-css-listbox-label` - An item's label
- PART `react-aria-css-listbox-description` - An item's description
- PART `react-aria-css-listbox-check` - The dropdown variant's check mark, shown on selected items
- PART `react-aria-css-listbox-loader` - The load-more row holding the progress circle; hidden while load_more: waits for nothing
- PART `react-aria-css-listbox-sentinel` - load_more: only - the mark whose nearing view asks for more options
- PART `react-aria-css-listbox-fields` - The hidden fields that submit the selection under name:
- WIRING root: `community--react-aria-css-listbox` registers; values selection_mode, variant, name, layout, orientation, actions; actions keydown on keydown, press on click, hover on pointermove | `poetry--core--roving-focus` registers; values orientation, loop; actions keydown on keydown
- BEHAVIOR roving_focus (on root) - Arrow, Home and End keys move focus across the group's items.
- RULE: items: is an array of { value:, label:, description:, disabled: } hashes; a { section:, items: [...] } hash groups items under a header.
- RULE: Always pass label: so the listbox has an accessible name.
- RULE: selection_mode: :single or :multiple makes items selectable; selected: lists the selected values.
- RULE: Listen for community--react-aria-css-listbox:change (detail.values) or pass name: to submit the selection in a form.
- RULE: layout: :grid and orientation: :horizontal change the default variant's layout; the dropdown variant is always a vertical stack.
- RULE: href: on an item makes it a link; actions: true makes every item act: listen for community--react-aria-css-listbox:action (detail.value, detail.href).
- RULE: load_more: true dispatches community--react-aria-css-listbox:load-more as the end of the list nears view; insert the next options before its [data-slot="react-aria-css-listbox-sentinel"] element, and remove that element when nothing is left.
