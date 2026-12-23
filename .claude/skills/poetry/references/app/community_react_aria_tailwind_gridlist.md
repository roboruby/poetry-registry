# community_react_aria_tailwind_gridlist - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_gridlist (`react_aria_tailwind_gridlist`)

Class: Community::ReactAriaTailwindGridlist::Component - BEM block `community-react_aria_tailwind_gridlist`.
- `actions:` (boolean) - default false - Rows have an action: a click or Enter on a row dispatches community--react-aria-tailwind-gridlist:action while nothing is selected.
- `empty_text:` (string) - default "No results." - What an empty grid says.
- `items:` (any) - default [] - The rows: { value:, label:, disabled:, content: } hashes (content: is HTML shown in place of the label), or { section:, items: [...] } hashes for a group under a header.
- `label:` (string) - The grid's accessible name.
- `name:` (string) - A form field name; the selection is submitted as hidden fields (name[] when multiple).
- `orientation:` (string) - one of vertical|horizontal, default "vertical" - vertical (a 200px column) or horizontal (a scrolling row).
- `selected:` (list) - default "dynamic" - The selected values.
- `selection_mode:` (symbol) - one of none|single|multiple, default "none" - none, single or multiple.
- PART `react-aria-tailwind-gridlist` - The role=grid root - selection, typeahead and roving focus ride here | states: data-orientation=vertical|horizontal (always); data-empty (the grid has no rows)
- PART `react-aria-tailwind-gridlist-section` - A role=rowgroup of rows under a header
- PART `react-aria-tailwind-gridlist-header` - A section's translucent header: a row holding the rowheader that names the section
- PART `react-aria-tailwind-gridlist-item` - One row (role=row); it wears data-slot react-aria-css-gridlist-item, the merged controller's item seam | states: data-selected (the row is selected (controller-written with aria-selected)); data-disabled (the row cannot be focused or selected); data-value (always - the row's value)
- PART `react-aria-tailwind-gridlist-selection` - The checkbox holder before the text
- PART `react-aria-tailwind-gridlist-fields` - The hidden fields under name: (data-slot react-aria-css-gridlist-fields, the merged controller's seam)
- WIRING root: `community--react-aria-tailwind-gridlist` registers; values actions, selection_mode, orientation; actions press on click, keydown on keydown | `community--react-aria-css-gridlist` registers; values selection_mode, layout, name; actions keydown on keydown, press on click | `poetry--core--roving-focus` registers; values orientation, loop; actions keydown on keydown
- BEHAVIOR roving_focus (on root) - Arrow, Home and End keys move focus across the group's items.
- RULE: items: is an array of { value:, label:, disabled: } hashes; a { section:, items: [...] } hash groups rows under a header.
- RULE: A row's content: (HTML, from capture or render) is shown in place of its label; label: still names the row and drives typeahead.
- RULE: actions: true makes a click or Enter on a row dispatch community--react-aria-tailwind-gridlist:action (detail.value) while nothing is selected; once a row is selected a click toggles and Enter does nothing, and Space and the checkbox always toggle.
- RULE: Always pass label: so the grid has an accessible name.
- RULE: selection_mode: :single or :multiple makes rows selectable, each with a checkbox; selected: lists the selected values.
- RULE: Listen for community--react-aria-css-gridlist:change (detail.values) or pass name: to submit the selection in a form.
