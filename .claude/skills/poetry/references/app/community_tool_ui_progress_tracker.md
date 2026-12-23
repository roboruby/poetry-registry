# community_tool_ui_progress_tracker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_progress_tracker (`tool_ui_progress_tracker`)

Class: Community::ToolUiProgressTracker::Component - BEM block `community-tool_ui_progress_tracker`.
- `choice:` (any) - A receipt: { outcome:, summary: }. When set the card renders as a receipt.
- `elapsed_time:` (integer) - Milliseconds elapsed; shown as a badge when above zero.
- `id:` (string) - required - A stable id for the payload, stamped as data-tool-ui-id.
- `steps:` (any) - required - The steps: an array of hashes with id:, label:, status: and an optional description:.
- PART `tool-ui-progress-tracker` - The root holding the card
- PART `tool-ui-progress-tracker-step` - One step row | states: data-status (pending, in-progress, completed or failed)
- RULE: steps: is an array of hashes with id:, label:, status: (pending, in-progress, completed or failed) and an optional description:.
- RULE: choice: { outcome:, summary: } switches to the receipt; outcome is success, partial, failed or cancelled.
