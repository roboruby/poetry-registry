# community_tool_ui_plan - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_plan (`tool_ui_plan`)

Class: Community::ToolUiPlan::Component - BEM block `community-tool_ui_plan`.
- `compact:` (boolean) - default false - Drops the header, the count and the progress bar.
- `description:` (string) - A muted line under the title.
- `id:` (string) - A stable id for the payload, stamped as data-tool-ui-id.
- `max_visible_todos:` (integer) - default 4 - How many todos show before the rest fold under "n more".
- `title:` (string) - required - The plan's heading.
- `todos:` (any) - required - The steps: an array of hashes with id:, label:, status: and an optional description:.
- PART `tool-ui-plan` - The root holding the card
- PART `tool-ui-plan-progress` - The progress bar under the count | states: data-complete (every todo is completed)
- PART `tool-ui-plan-todo` - One todo row | states: data-status (pending, in_progress, completed or cancelled)
- PART `tool-ui-plan-more` - The "n more" disclosure holding the folded todos
- RULE: todos: is an array of hashes with id:, label:, status: (pending, in_progress, completed or cancelled) and an optional description:.
- RULE: Re-render the plan with new statuses as the work moves; the server renders the finished state.
