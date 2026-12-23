# community_assistant_ui_agent_status - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_agent_status (`assistant_ui_agent_status`)

Class: Community::AssistantUiAgentStatus::Component - BEM block `community-assistant_ui_agent_status`.
- `now:` (integer) - The time running clocks measure against, in epoch ms; set, they show that text and do not tick (defaults to the clock).
- `tasks:` (any) - default [] - The thread's tasks, in order.
- `tray:` (boolean) - default false - true opens a popover listing every task (the original's TaskTray).
- PART `assistant-ui-agent-status` - The root of either variant
- PART `assistant-ui-agent-status-tray` - The task list in the popover
- PART `assistant-ui-agent-status-tray-item` - One task row | states: data-state=working|waiting|done|failed|cancelled (the task's state)
- PART `assistant-ui-agent-status-tray-more` - The Show N more button
- WIRING tray: `community--assistant-ui-agent-status` registers; values page_size; actions morphed on turbo:morph-element
- WIRING tray_item: `community--assistant-ui-agent-status` targets row
- WIRING tray_more: `community--assistant-ui-agent-status` actions more on click; targets more
- RULE: tasks: is the thread's task list in order: { id:, message_id:, tool_name:, args:, status:, reason:, is_error:, timing: { started_at:, completed_at: }, depth: }.
- RULE: status is running, requires-action, complete or error; timing is epoch milliseconds.
- RULE: tray: false renders nothing unless a task runs or waits; tray: true renders nothing only when there are no tasks.
- RULE: now: (epoch ms) fixes the time running clocks measure against; they then do not tick.
- RULE: The pill is assistant_ui_elements_agent_status; the clocks are assistant_ui_elements_task.
