# community_astryx_component_table - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_table (`astryx_component_table`)

Class: Community::AstryxComponentTable::Component - BEM block `community-astryx_component_table`.
- `allow_unsorted:` (boolean) - default true - A sorted column's third press clears the sort (the rows' own order); false cycles ascending and descending.
- `collapsed_groups:` (any) - The group keys folded at load: their rows are drawn hidden.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - Cell padding: compact (4/8px), balanced (8/12px) or spacious (12/16px).
- `dividers:` (symbol) - one of rows|columns|grid|none, default "rows" - Rules between cells: rows, columns, grid or none. The heading row is always ruled.
- `empty_row:` (boolean) - default true - With an empty rows:, a row holding the empty state; false leaves the body empty.
- `expanded:` (any) - With table.expanded_row: the keys whose panel is open at load.
- `group_by:` (any) - Groups the rows under a header row each: a key or a proc, or a hash of named groupings ({ status: :status, owner: ->(row) { } }) the browser switches between with --group-by.
- `group_order:` (any) - The groups' order: a list of group keys (the rest follow in the rows' order), or a hash of lists by grouping.
- `grouping:` (any) - With a hash group_by:, the grouping drawn at load (its first otherwise).
- `hidden_columns:` (any) - The column keys hidden at load; set (even to []) to let --hide-columns hide and show columns in the browser.
- `hover:` (boolean) - default false - Washes the body row under the pointer, on devices that hover.
- `id_key:` (any) - Each row's identity, written as data-key on its <tr>: a key (:id) or a proc (->(row) { row.slug }).
- `label:` (string) - Names the table (aria-label) and its scroll region; the region is "Table" otherwise.
- `labelled_by:` (string) - The id of the element that names the table and its scroll region.
- `multi_sort:` (boolean) - default false - Shift and a press adds a column as a tie-breaker; each sorted heading shows its rank.
- `row_count:` (integer) - The total rows across every page, for aria-rowcount; -1 when row_index_start: is set alone.
- `row_filter:` (any) - A proc: rows it answers false for are drawn hidden; true wires the --filter command with every row shown.
- `row_index_start:` (integer) - The aria-rowindex of the first body row (a page's offset plus one); turns on aria-rowindex and aria-rowcount.
- `row_label:` (any) - Each row's name for its box ("Select Alice") and chevron ("Expand Alice"): a key (:name) or a proc.
- `row_status:` (any) - A proc answering a row's status ({ color: :accent, label: "Unread" }, { status: :error, label: }, { icon: :flag, color: :orange, label: }) or nil: a 28px gutter before the box column with its dot or icon.
- `rows:` (any) - The rows: hashes or objects. Unset, the block composes the table's sections itself (children mode).
- `selectable:` (any) - A proc: a row it answers false for has no box and stays out of select-all.
- `selected:` (any) - The keys selected at load: id_key:'s values, as strings.
- `selection:` (boolean) - default false - A leading column of boxes, select-all (checked, mixed or clear) in its heading.
- `selection_highlight:` (boolean) - default true - false keeps a selected row's wash off; aria-selected and data-selected stay.
- `sort:` (any) - The sort at load: { key: :name, direction: :ascending | :descending }, or a list of them (the first sorts, the rest break ties). The rows are sorted here; the heading wears aria-sort and its glyph.
- `sticky_columns:` (any) - Pins columns while the region scrolls sideways: { start: [:name], end: [:status] }. Every column before a start key (the box column too) and after an end key pins with it.
- `striped:` (boolean) - default false - Paints every even body and footer row in the muted colour.
- `text_overflow:` (symbol) - one of wrap|truncate, default "wrap" - wrap (text wraps, the row grows) or truncate (one line with an ellipsis; default-rendered text shows the full text in a tooltip when cut).
- `vertical_align:` (symbol) - one of middle|top|bottom, default "middle" - Where body cells sit in their row: middle, top or bottom.
Slots: empty_state (What an empty rows: shows in place of the compact "No data" empty state.).
- PART `astryx-component-table` - The scroll region: a group named after the table, scrolling sideways, around Poetry's table | states: data-density=compact|balanced|spacious (always); data-dividers=rows|columns|grid|none (always); data-striped (set when striped: is true); data-hover (set when hover: is true); data-vertical-align=middle|top|bottom (always); data-text-overflow=wrap|truncate (always); data-layout=fixed|auto (always: fixed with rows:, auto when the block composes the sections); data-scrollable (set by the controller while the table is wider than the region (with tabindex="0")); data-scroll-start (set by the controller while content is hidden past the start edge); data-scroll-end (set by the controller while content is hidden past the end edge); data-astryx-component-table-widths (set when columns have widths: the name the widths' <style> block is scoped to); data-selection (set when selection: is true); data-selected-count (with selection:, how many rows are selected, kept current by the controller); data-selection-highlight=false (set when selection_highlight: is false); data-expansion (set when table.expanded_row declares panels); data-row-status (set when row_status: adds the status gutter); data-grouped (set when group_by: groups the rows); data-grouping (with group_by:, the grouping drawn (default for a single one), kept current by --group-by); data-filterable (set when row_filter: wires --filter); data-sticky-start (set when sticky_columns: pins columns to the start edge); data-sticky-end (set when sticky_columns: pins columns to the end edge); data-columns (set when hidden_columns: lets --hide-columns hide and show columns)
- PART `astryx-component-table-empty` - The row holding the empty state when rows: is empty
- PART `astryx-component-table-sort` - A sortable heading's row: the label, the Sort button and, with multi_sort:, the rank | states: data-direction=ascending|descending (set while the column sorts); data-align=start|center|end (set when the column has align:)
- PART `astryx-component-table-sort-label` - The heading's label, which names its Sort button and its <th>
- PART `astryx-component-table-sort-rank` - With multi_sort:, the column's place among the sorted columns
- PART `astryx-component-table-select` - The selection column's cell content: a box, centred
- PART `astryx-component-table-expansion-heading` - The chevron column's heading, for assistive technology only
- PART `astryx-component-table-toggle` - A row's chevron button: aria-expanded, aria-controls its panel
- PART `astryx-component-table-panel` - A row's detail panel row (data-expansion-panel), hidden while the row is closed
- PART `astryx-component-table-panel-cell` - The panel's one cell across every column
- PART `astryx-component-table-heading` - A heading with seats: header_before:, the label (or sort row), then header_after:
- PART `astryx-component-table-heading-label` - The heading's label, or its sort row, inside a heading with seats
- PART `astryx-component-table-heading-after` - header_after:'s controls, after the label or the Sort button
- PART `astryx-component-table-heading-below` - header_below:'s controls, under the heading's row
- PART `astryx-component-table-group-cell` - A group header row's one cell across every column
- PART `astryx-component-table-group` - A group header's chevron and label, held at the start edge while the region scrolls
- PART `astryx-component-table-group-toggle` - A group header's chevron button: aria-expanded, named for its group
- PART `astryx-component-table-group-label` - The default group label: the group's key and its count
- PART `astryx-component-table-group-count` - The default label's count, (n); the number is [data-astryx-component-table-group-count]
- PART `astryx-component-table-status` - A row status's dot or icon: role img, named by its label, its tooltip's trigger | states: data-color=accent|success|error|warning|red|orange|green|yellow|blue|gray (always)
- WIRING root: `community--astryx-component-table` registers; values sort (if sortable?), allow_unsorted (if sortable?), multi_sort (if sortable?), words (if sortable?); actions morphed on turbo:morph-element, press on click (if pressable?), checked on poetry:checkbox:change (if selection_on?), command on command (if plugged?)
- RULE: Pass rows: and declare each column with table.column(key:, header:, width:, align:) inside the block; a block on the column renders rich cells.
- RULE: width: is table.proportional(n, min_width:) or table.pixel(n), never a bare number; leave it out for an equal share with a 60px floor.
- RULE: Without rows:, compose the sections with table.header, table.body and table.footer holding table.row, table.header_cell and table.cell.
- RULE: Give the table label: when the page has more than one; its scroll region is named after it.
- RULE: Sort with sortable: true on a column and sort: { key:, direction: } for the load's order; sort_value: ->(row) { } is what it compares.
- RULE: Selection and expansion need id_key: so the events and commands name rows; give row_label: so each box and chevron is named.
