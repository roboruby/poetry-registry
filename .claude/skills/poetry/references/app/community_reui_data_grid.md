# community_reui_data_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_data_grid (`reui_data_grid`)

Class: Community::ReuiDataGrid::Component - BEM block `community-reui_data_grid`.
Content block REQUIRED (the columns (grid.column) and the parts: grid.container, grid.scroll_area, grid.table and grid.pagination) - a blockless call raises.
- `cell_border:` (boolean) - default false - A rule between columns as well as rows.
- `children_key:` (any) - Tree rows: the key (or method) holding a row's child rows. Pages count the top rows only.
- `column_order:` (any) - Column ids in the order to draw them; columns it leaves out follow in declaration order.
- `columns_movable:` (boolean) - default false - The column menu moves a column left or right.
- `columns_pinnable:` (boolean) - default false - The column menu pins a column to either edge, where it stays while the rest scrolls.
- `columns_resizable:` (boolean) - default false - Columns keep their size: in pixels, a handle on each header resizes one, and a filler takes the room left.
- `dense:` (boolean) - default false - Tighter cells: 32px headers, 6px by 8px cell padding.
- `empty_message:` (string) - The words of an empty table (the empty label by default).
- `expanded:` (any) - default [] - The ids of the rows open at load, or true for every row.
- `footer_background:` (boolean) - default false - The foot rows in the muted colour.
- `header_background:` (boolean) - default false - The header row in the muted colour.
- `header_border:` (boolean) - default true - A rule under the header row.
- `header_sticky:` (boolean) - default false - Keeps the header in view while a scroll area with a height scrolls.
- `id_key:` (any) - default "id" - The key (or method) of each row's id, written as data-row-id.
- `label:` (string) - The scroll region's accessible name ("Data grid" by default).
- `labels:` (any) - default {} - Overrides for the built-in strings, by LABELS key.
- `loading:` (boolean) - default false - Draws the loading state in place of the rows.
- `loading_message:` (string) - The spinner's words (the loading label by default).
- `loading_mode:` (symbol) - one of skeleton|spinner, default "skeleton" - skeleton (a page of rows of each column's skeleton:) or spinner.
- `path:` (any) - ->(params) { url } for every sort, page and page-size link; params carry sort, dir, page, q and per_page.
- `per_page:` (integer) - default 10 - The page size, shown in the rows-per-page select.
- `render_row:` (any) - ->(row, index, html) { html }: receives each body row's markup and returns what is drawn.
- `row_attributes:` (any) - ->(row, index) { { data: {...} } }: attributes merged onto each body <tr>.
- `row_border:` (boolean) - default true - A rule under each row (false for the light table).
- `row_detail:` (any) - ->(row) { markup }: a full-width panel under each row, opened by grid.row_expand.
- `row_rounded:` (boolean) - default false - Rounds each row's ends, for stripes and the hover wash.
- `rows:` (any) - default [] - The rows of the current page: hashes (symbol or string keys) or objects, in the order the host's scope returned them.
- `state:` (any) - A Poetry::Ui::DataTable::State: the sorted column, its direction and the page. A sortable column must be in its sortable: list.
- `striped:` (boolean) - default false - Every odd row in the muted colour, with no rules.
- `total:` (integer) - How many rows there are in all, for the range and the page count (the rows' count when unset).
- `width:` (symbol) - one of fixed|auto, default "fixed" - fixed spreads the columns' size: over the width; auto sizes them by content.
- PART `reui-data-grid` - The grid: the parts the block writes, the controller's root
- PART `reui-data-grid-container` - grid.container: the clipping box around the scroll area
- PART `reui-data-grid-scroll-area` - grid.scroll_area: Poetry's ScrollArea, a named region that scrolls
- PART `reui-data-grid-toolbar` - grid.toolbar: a row for controls above the table
- PART `reui-data-grid-table-viewport` - The box the table draws in
- PART `reui-data-grid-table` - The <table> | states: data-width=fixed|auto (always); data-resizable (columns_resizable:); data-pinnable (columns_pinnable:)
- PART `reui-data-grid-header` - The <thead>
- PART `reui-data-grid-head-row` - The header row
- PART `reui-data-grid-head` - A header cell | states: data-column-id (its column's id); data-column-index (its place, from 0); data-pinned=start|end (when pinned); data-last-col=start|end (on the pinned edge)
- PART `reui-data-grid-fill-head` - The filler header cell of a resizable grid
- PART `reui-data-grid-spacer` - The gap under the header of a striped or rule-less grid
- PART `reui-data-grid-body` - The <tbody>
- PART `reui-data-grid-row` - A body row | states: data-row-id (the row's id); data-row-index (its place in the body, from 0); data-depth (a tree row's depth, from 1); data-parent-row-id (its parent row's id)
- PART `reui-data-grid-cell` - A body cell | states: data-column-id (its column's id); data-column-index (its column's place, from 0); data-row-index (its row's place, from 0); data-pinned=start|end (when pinned)
- PART `reui-data-grid-fill-cell` - The filler cell of a resizable grid's row
- PART `reui-data-grid-detail-row` - row_detail:'s panel row under a row, shown while the row is open
- PART `reui-data-grid-skeleton-row` - A loading row
- PART `reui-data-grid-empty` - The words of an empty table
- PART `reui-data-grid-spinner` - The spinner of a loading table
- PART `reui-data-grid-foot` - The <tfoot> holding the table block's foot rows
- PART `reui-data-grid-foot-row` - grid.foot_row
- PART `reui-data-grid-foot-cell` - grid.foot_cell
- PART `reui-data-grid-column-header` - grid.column_header: the label, the sort link or the menu
- PART `reui-data-grid-column-label` - A column header's plain label
- PART `reui-data-grid-unpin` - The unpin button's holder, shown while the column is pinned
- PART `reui-data-grid-unpin-button` - The unpin button
- PART `reui-data-grid-resize-handle` - A header's resize handle (role=separator) | states: data-resizing (while it drags)
- PART `reui-data-grid-select-all` - grid.select_all: Poetry's Checkbox over every row
- PART `reui-data-grid-row-select` - grid.row_select: Poetry's Checkbox for one row
- PART `reui-data-grid-row-expand` - grid.row_expand: the indent and the toggle of a tree row | states: data-depth (the row's depth)
- PART `reui-data-grid-row-expand-button` - The toggle, aria-expanded while the row is open
- PART `reui-data-grid-pagination` - grid.pagination: rows per page, the range and the pages
- PART `reui-data-grid-page-size` - The rows-per-page label and select | states: data-urls (each page size's link, as JSON)
- PART `reui-data-grid-page-nav` - The range and the page buttons
- PART `reui-data-grid-page-info` - The "1 - 5 of 10" range
- PART `reui-data-grid-pages` - The previous, page and next buttons
- WIRING root: `community--reui-data-grid` registers; actions command on command, selectionChanged on poetry:checkbox-group:change | `poetry--core--checkbox-group` registers; actions changed on poetry:checkbox:change
- WIRING select_all: `poetry--core--checkbox-group` targets all
- WIRING row_select: `poetry--core--checkbox-group` targets item
- WIRING row_expand_button: `community--reui-data-grid` actions toggleRow on click
- WIRING resize_handle: `community--reui-data-grid` actions resizeStart on pointerdown, resizeKey on keydown, resizeReset on dblclick
- WIRING unpin_button: `community--reui-data-grid` actions unpin on click
- WIRING page_size: `community--reui-data-grid` actions pageSize on poetry:select:change
- RULE: Declare every column with grid.column(id, title:, size:) { |row| cell } BEFORE writing grid.table; the cell block returns or writes the cell's markup.
- RULE: Sorting and paging are links: pass state: Poetry::Ui::DataTable::State.from_params(params, sortable: [...]), per_page:, total: and path: ->(params) { url }, and hand in only the current page of rows.
- RULE: header: :column_header draws the sort button or the column menu; header: :select_all with { grid.row_select } as the cell makes a selection column; grid.row_expand goes in a tree column's cell.
- RULE: Listen for community--reui-data-grid:selection-change, :expanded-change, :column-order-change, :column-pin-change and :column-resize to keep what a person changed.
