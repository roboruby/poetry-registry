# community_astryx_component_table_selection_toolbar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_table_selection_toolbar (`astryx_component_table_selection_toolbar`)

Class: Community::AstryxComponentTableSelectionToolbar::Component - BEM block `community-astryx_component_table_selection_toolbar`.
- `clear_label:` (string) - The clear button's words. Default: "Unselect All".
- `count_label:` (string) - The count's words, with %{count} for the number (default "%{count} selected"); empty shows no count.
- `dividers:` (any) - default [] - The sides that draw a 1px rule: any of top, bottom, start, end.
- `gap:` (float) - default 1 - The gap between the lanes and the controls: a step of the spacing scale.
- `label:` (string) - The toolbar's accessible name. Default: "Bulk actions".
- `selected_count:` (integer) - default 0 - How many rows the table starts with selected; the bar is hidden at 0.
- `size:` (symbol) - one of sm|md|lg, default "sm" - sm, md or lg: the toolbar's size; pass the same size to the buttons you add.
- `table:` (string) - required - The id of the table whose selection the bar shows and clears.
- `variant:` (symbol) - one of section|transparent|muted, default "muted" - The bar's fill: transparent, section or muted.
Slots: start_content (The host's bulk actions, at the start of the bar: sm ghost buttons.), center_content (Content in the middle of the bar; switches the toolbar to three lanes.).
- PART `astryx-component-table-selection-toolbar` - The wrapper: the bar and the status line | states: data-selected-count (the number of rows selected, kept current)
- PART `astryx-component-table-selection-toolbar-bar` - The toolbar's holder, hidden (the attribute) while nothing is selected
- PART `astryx-component-table-selection-toolbar-count` - The count's text, in the end lane
- PART `astryx-component-table-selection-toolbar-status` - A visually hidden polite status that speaks the new count, never on load
- WIRING root: `community--astryx-component-table-selection-toolbar` registers; values table, count_label, selected; actions morphed on turbo:morph-element
- WIRING bar: `community--astryx-component-table-selection-toolbar` targets bar
- WIRING count: `community--astryx-component-table-selection-toolbar` targets count
- WIRING status: `community--astryx-component-table-selection-toolbar` targets status
- RULE: table: is the id of the astryx_component_table (selection: true) the bar belongs to; the table needs that id:.
- RULE: Pass selected_count: the number of rows the table starts with selected, from the same selected: the table gets.
- RULE: Put the actions in with_start_content, sized :sm. A button that clears the selection takes command: "--clear-selection" and commandfor: the table's id.
- RULE: Place the bar yourself, above the table or in a sticky wrapper; it never goes inside the table.
