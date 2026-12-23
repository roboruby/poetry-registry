# community_assistant_ui_elements_spec_sheet - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_spec_sheet (`assistant_ui_elements_spec_sheet`)

Class: Community::AssistantUiElementsSpecSheet::Component - BEM block `community-assistant_ui_elements_spec_sheet`.
- `id:` (string) - default nil - DOM id of the root.
- `rows:` (any) - default [] - Rows {label:, value:, emphasis:}.
- `subtitle:` (string) - default nil - A muted line under the title.
- `title:` (string) - The card title.
- `visible_count:` (any) - default 0 - How many rows show.
- PART `assistant-ui-elements-spec-sheet` - The card root
- PART `assistant-ui-elements-spec-sheet-title` - The title
- PART `assistant-ui-elements-spec-sheet-subtitle` - The subtitle
- PART `assistant-ui-elements-spec-sheet-rows` - The rows list
- PART `assistant-ui-elements-spec-sheet-row` - One row (data-emphasis)
- PART `assistant-ui-elements-spec-sheet-label` - A row's label
- PART `assistant-ui-elements-spec-sheet-value` - A row's value
- RULE: rows: are hashes {label:, value:, emphasis:}; only the first visible_count are rendered (clamped to the row count).
- RULE: id: becomes the root's DOM id so the host can replace the card as rows arrive.
