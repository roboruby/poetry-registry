# community_manifest_table - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_table (`manifest_table`)

Class: Community::ManifestTable::Component - BEM block `community-manifest_table`.
- `actions:` (any) - default [] - The action buttons to show: any of copy, download, share.
- `columns:` (any) - The columns: { header:, accessor:, sortable:, width:, align: (left, center, right), render: (a lambda that answers the cell) }.
- `compact:` (boolean) - default false - Shorter rows.
- `display_mode:` (symbol) - one of inline|pip|fullscreen, default "inline" - inline (the card; pip renders the same) or fullscreen (filters, sort, pages).
- `empty_message:` (string) - default "No data available" - Shown when there are no rows.
- `last_updated:` (any) - When the data was fetched (a Time or a parseable string), shown as 'Data as of ...'.
- `loading:` (boolean) - default false - Shows skeleton rows instead of data.
- `max_rows:` (integer) - default 5 - How many rows the inline card shows.
- `refreshable:` (boolean) - default false - Enables the Refresh button (it dispatches community--manifest-table:refresh).
- `rows:` (any) - The rows, each a hash read through the columns' accessors.
- `selectable:` (symbol) - one of none|single|multi, default "none" - Row selection: none, single or multi.
- `selected:` (any) - The row index (or list of indexes) selected on first render.
- `show_footer:` (boolean) - default true - Shows the footer (inline).
- `show_header:` (boolean) - default true - Shows the title bar (inline).
- `sticky_header:` (boolean) - default false - Pins the column headers while the rows scroll (inline).
- `title:` (string) - The title in the header bar.
- `title_image:` (string) - An image URL shown beside the title.
- `total_rows:` (integer) - The full row count, for '+N more' when rows: holds only a first batch.
- PART `manifest-table` - The root: the inline card, or the fullscreen panel
- PART `manifest-table-header` - The title bar with the title, icon and actions
- PART `manifest-table-row` - One row (a table row, or a card below sm) | states: data-selected
- PART `manifest-table-footer` - The footer with the count, the timestamp and Refresh
- PART `manifest-table-pagination` - Fullscreen paging: the range and Previous/Next
- WIRING root: `community--manifest-table` registers; values selectable, fullscreen, max_rows, page_size, records; actions selectAll on poetry:checkbox:change
- WIRING row: `community--manifest-table` actions pick on click/keydown; targets row
- WIRING head: `community--manifest-table` actions sort on click/keydown; targets head
- WIRING act: `community--manifest-table` actions act on click
- WIRING page: `community--manifest-table` actions turn on click
- RULE: columns: is a list of { header:, accessor:, sortable:, width:, align: } (accessor may be a dot path); rows: a list of hashes. With neither, the demo people show.
- RULE: A column's render: is a lambda that answers the cell for a value, ->(value, row, index); sorting, filters and the action payloads still read the value. Below sm a row is one button, so answer text, badges and icons, never a link or a button.
- RULE: actions: names the buttons, from copy (selectable: :single), download and share (selectable: :multi); each dispatches community--manifest-table:<action> with { rows }.
- RULE: refreshable: true enables Refresh (community--manifest-table:refresh); the inline expand button dispatches community--manifest-table:expand. The host switches display_mode.
