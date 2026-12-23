# community_react_aria_css_gridlist - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_gridlist (`react_aria_css_gridlist`)

Class: Community::ReactAriaCssGridlist::Component - BEM block `community-react_aria_css_gridlist`.
- `actions:` (boolean) - default false - Every card acts: while nothing is selected, Enter or a press dispatches the action event.
- `empty_text:` (string) - default "No results." - What an empty grid says.
- `items:` (any) - default [] - The cards: { value:, title:, description:, src:, alt:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header.
- `label:` (string) - The grid's accessible name.
- `layout:` (symbol) - one of grid|stack, default "grid" - grid (responsive columns) or stack (one column).
- `loading:` (boolean) - default false - Shows the load-more spinner after the last card.
- `name:` (string) - A form field name; the selection is submitted as hidden fields (name[] when multiple).
- `selected:` (list) - default "dynamic" - The selected values.
- `selection_mode:` (symbol) - one of none|single|multiple, default "none" - none, single or multiple.
- `size:` (symbol) - one of default|small, default "default" - default (200px cards) or small (150px cards).
- PART `react-aria-css-gridlist` - The role=grid root - selection, typeahead and roving focus ride here | states: data-layout=grid|stack (always); data-size=default|small (always); data-empty (the grid has no items)
- PART `react-aria-css-gridlist-section` - A role=rowgroup of cards under a header
- PART `react-aria-css-gridlist-header` - A section's sticky header: a row holding the rowheader that names the section
- PART `react-aria-css-gridlist-item` - One card (role=row) | states: data-selected (the card is selected (controller-written with aria-selected)); data-disabled (the card cannot be focused or selected); data-value (always - the card's value); data-href (the card is a link to this address)
- PART `react-aria-css-gridlist-cell` - The card's gridcell, a column of image and text
- PART `react-aria-css-gridlist-selection` - The checkbox holder over the image (multiple mode)
- PART `react-aria-css-gridlist-image` - The card's image
- PART `react-aria-css-gridlist-title` - The card's title
- PART `react-aria-css-gridlist-description` - The card's description
- PART `react-aria-css-gridlist-loader` - The load-more row holding the progress circle
- PART `react-aria-css-gridlist-fields` - The hidden fields that submit the selection under name:
- WIRING root: `community--react-aria-css-gridlist` registers; values selection_mode, layout, name, actions; actions keydown on keydown, press on click | `poetry--core--roving-focus` registers; values orientation, loop; actions keydown on keydown
- BEHAVIOR roving_focus (on root) - Arrow, Home and End keys move focus across the group's items.
- RULE: items: is an array of { value:, title:, description:, src:, alt:, disabled: } hashes; a { section:, items: [...] } hash groups items under a header.
- RULE: Always pass label: so the grid has an accessible name.
- RULE: selection_mode: :single or :multiple makes items selectable (multiple adds a checkbox per card); selected: lists the selected values.
- RULE: Listen for community--react-aria-css-gridlist:change (detail.values) or pass name: to submit the selection in a form.
- RULE: href: on an item makes the card a link; actions: true makes every card act: listen for community--react-aria-css-gridlist:action (detail.value).
