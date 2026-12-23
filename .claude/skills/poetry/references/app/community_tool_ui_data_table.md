# community_tool_ui_data_table - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_data_table (`tool_ui_data_table`)

Class: Community::ToolUiDataTable::Component - BEM block `community-tool_ui_data_table`.
- `columns:` (any) - default [] - The columns: { key:, label:, abbr:, sortable:, align:, width:, priority:, hide_on_mobile:, format: }.
- `data:` (any) - default [] - The rows, each a hash keyed by column key.
- `default_sort:` (any) - The initial order: { by:, direction: :asc or :desc }.
- `empty_message:` (string) - default "No data available" - Shown when there are no rows.
- `layout:` (symbol) - one of auto|table|cards, default "auto" - auto (table when wide, cards when narrow), table or cards.
- `locale:` (string) - default "en-US" - The locale the browser sorts text with.
- `max_height:` (string) - Caps the table's height (any CSS length); it scrolls inside.
- `row_id_key:` (string) - The column whose value identifies a row.
- PART `tool-ui-data-table` - The root: the table layout, the card layout and the sort announcement
- PART `tool-ui-data-table-table` - The bordered scroll frame around the table
- PART `tool-ui-data-table-cards` - The stack of row cards
- PART `tool-ui-data-table-card` - One row's card when no column sits behind a toggle (otherwise each row is a collapsible)
- WIRING root: `community--tool-ui-data-table` registers; values sort_by, direction, keys, labels, locale; actions sort on click
- WIRING row: `community--tool-ui-data-table` targets row
- WIRING head: `community--tool-ui-data-table` targets head
- WIRING announcement: `community--tool-ui-data-table` targets announcement
- RULE: columns: is the tool's column list ({ key:, label:, format: { kind: ... } }); data: its rows, keyed by column key.
- RULE: Sorting runs in the browser; default_sort: { by:, direction: } is the order the server renders.
- RULE: layout: :auto shows the table in a container 28rem or wider and cards below it.
