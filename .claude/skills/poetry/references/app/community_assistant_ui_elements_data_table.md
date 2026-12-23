# community_assistant_ui_elements_data_table - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_data_table (`assistant_ui_elements_data_table`)

Class: Community::AssistantUiElementsDataTable::Component - BEM block `community-assistant_ui_elements_data_table`.
- `caption:` (string) - default nil - A screen-reader caption for the table.
- `columns:` (any) - required - The columns, each { key:, label:, format:, align:, sortable:, priority:, width: }.
- `empty_message:` (string) - default "No rows" - What an empty table says.
- `locale:` (string) - default "en-US" - The formatting locale: dates in the browser; the server writes en-US.
- `relative_to:` (any) - default nil - Epoch ms relative dates count from; when nil, the viewer's clock, kept current on a timer.
- `row_key:` (any) - default nil - The row field that identifies a row (written as data-row-key).
- `rows:` (any) - default [] - The rows, hashes keyed by column key.
- `sort:` (any) - default nil - The sort the server renders: { key:, direction: "asc" | "desc" }.
- PART `assistant-ui-elements-data-table` - The root, a container
- PART `assistant-ui-elements-data-table-table` - The table, shown from the container's md width
- PART `assistant-ui-elements-data-table-sort` - A sortable header's button, data-key the column key
- PART `assistant-ui-elements-data-table-row` - One table row, carrying data-index and data-rank-<column>
- PART `assistant-ui-elements-data-table-card` - One card in the narrow list, carrying the same ranks
- PART `assistant-ui-elements-data-table-cell` - One value, a td or a card's dd
- PART `assistant-ui-elements-data-table-date` - A date value: data-date the value as given, data-date-style date, datetime or relative
- PART `assistant-ui-elements-data-table-badge` - A badge value | states: data-tone=neutral|success|warning|danger (the badge's tone)
- PART `assistant-ui-elements-data-table-empty` - The empty message, role status
- PART `assistant-ui-elements-data-table-announcement` - The polite live region the sort announces into
- WIRING root: `community--assistant-ui-elements-data-table` registers; values sort_key, sort_direction, locale, relative_to (if relative_to_given?)
- RULE: columns: is a list of { key:, label:, format:, align:, sortable:, priority:, width: }; format is { kind: text|number|currency|percent|delta|date|boolean|link|badge|list, ... } with the original's keys in snake_case.
- RULE: rows: is a list of hashes keyed by column key; a nil value prints a muted none and sorts last in both directions.
- RULE: sort: is { key:, direction: asc|desc } or nil; the server renders that order and the browser takes over from there.
