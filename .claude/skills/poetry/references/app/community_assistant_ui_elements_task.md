# community_assistant_ui_elements_task - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_task (`assistant_ui_elements_task`)

Class: Community::AssistantUiElementsTask::Component - BEM block `community-assistant_ui_elements_task`.
- `now:` (integer) - The time a running clock measures against, in epoch ms; set, the clock shows that text and does not tick (defaults to the clock).
- `running:` (boolean) - default false - Whether the tool call is running; a clock ticks only while it is.
- `timing:` (any) - The part's timing: { started_at:, completed_at: } in epoch milliseconds.
- PART `assistant-ui-elements-task` - The elapsed-time text
- WIRING root: `community--assistant-ui-elements-task` registers; values started_at (if ticking?)
- RULE: timing: is { started_at:, completed_at: } in epoch milliseconds; running: is whether the tool call is running.
- RULE: now: (epoch ms) fixes the time a running clock measures against; it then does not tick.
- RULE: Pure functions (task_state_of, task_label, task_meta, format_elapsed, elapsed_ms) live in Community::AssistantUiElementsTaskHelper.
