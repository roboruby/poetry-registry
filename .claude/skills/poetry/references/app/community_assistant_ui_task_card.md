# community_assistant_ui_task_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_task_card (`assistant_ui_task_card`)

Class: Community::AssistantUiTaskCard::Component - BEM block `community-assistant_ui_task_card`.
- `answer_url:` (string) - Where a nested tool fallback's answers post; defaults to approval_url:.
- `approval_url:` (string) - Where a waiting task's decision posts (passed to nested tool fallbacks too).
- `can_answer:` (boolean) - default true - The thread can answer tool calls (the original's answerToolCall capability); false shows only the prompt.
- `now:` (integer) - The time to measure a running task's elapsed time against, in epoch ms; set, the clock renders that text and does not tick (defaults to the clock).
- `part:` (any) - One task: a tool-call part with messages:, symbol or string keys.
- `parts:` (any) - A group of task parts; a group of one renders that task alone.
- PART `assistant-ui-task-card` - The root: one task ("part_<id>" with data-status) or a group | states: data-status=running|requires-action|complete|error (a single task's status)
- PART `assistant-ui-task-card-group` - The group: summary, lanes and Show more
- PART `assistant-ui-task-card-group-summary` - The group's counts line
- PART `assistant-ui-task-card-group-lane` - One task in the group, hidden past the shown page
- PART `assistant-ui-task-card-group-more` - Show N more
- PART `assistant-ui-task-card-transcript-message` - A transcript message | states: data-role=user|assistant|system (the message's role)
- PART `assistant-ui-task-card-role` - The message's role label
- PART `assistant-ui-task-card-error` - A failed task's error
- PART `assistant-ui-task-card-args` - A waiting task's arguments above the approval: a named region that scrolls and takes focus
- PART `assistant-ui-task-card-approval` - A waiting task's prompt and decision controls
- PART `assistant-ui-task-card-choices` - The prompt and the decision buttons, hidden while an option's confirm step shows
- PART `assistant-ui-task-card-confirm` - An option's confirm step (title, description, grants, Confirm and Back), shown in place of the choices
- PART `assistant-ui-task-card-result` - The task's result
- WIRING root: `community--assistant-ui-task-card` registers (if controlled?); values page (if paged?); actions morphed on turbo:morph-element (if controlled?)
- WIRING group_lane: `community--assistant-ui-task-card` targets lane (if paged?)
- WIRING group_more: `community--assistant-ui-task-card` actions more on click; targets more
- RULE: part: is one task (a tool-call part with messages:); parts: is a group of them. Pass one or the other.
- RULE: status is "running", "requires-action", "complete" or "error" (reason: "cancelled", error: the message); timing: is {started_at:, completed_at:} in epoch ms and ticks while the task runs or waits, unless now: (epoch ms) fixes the time it is measured against.
- RULE: A pending approval posts to approval_url: as approval[tool_call_id], approval[id] and approval[option_id] or approval[approved]; can_answer: false (the thread cannot answer tool calls) leaves only the prompt.
- RULE: A waiting task shows its arguments (args_text:, else args: as JSON) above the approval, in a box that scrolls past 12rem, unless can_answer: is false.
