# community_assistant_ui_elements_task_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_task_card (`assistant_ui_elements_task_card`)

Class: Community::AssistantUiElementsTaskCard::Component - BEM block `community-assistant_ui_elements_task_card`.
- `elapsed:` (string) - The elapsed time text ("12s").
- `label:` (string) - The task's label.
- `meta:` (string) - A short tag beside the label (an agent or model name).
- `open:` (boolean) - default false - The transcript's initial state.
- `state:` (string) - one of working|waiting|done|failed|cancelled, default "working" - working, waiting, done, failed or cancelled.
- `toggleable:` (boolean) - default true - false fixes the transcript at open: and disables the header.
Slots: actions (A row under the header for controls, such as two small poetry_buttons.), result (The task's result, a short line at the foot of the card.).
- PART `assistant-ui-elements-task-card` - The card | states: data-state=working|waiting|done|failed|cancelled (the task's state)
- PART `assistant-ui-elements-task-card-trigger` - The header button: icon, label, meta, elapsed, chevron; aria-expanded with a transcript
- PART `assistant-ui-elements-task-card-state-icon` - The state icon
- PART `assistant-ui-elements-task-card-actions` - The actions row
- PART `assistant-ui-elements-task-card-transcript` - The transcript, hidden while closed
- PART `assistant-ui-elements-task-card-result` - The result line
- WIRING root: `community--assistant-ui-elements-task-card` registers (if transcript?); actions morphed on turbo:morph-element (if transcript?)
- WIRING trigger: `community--assistant-ui-elements-task-card` actions toggle on click (if interactive?); targets trigger (if transcript?)
- WIRING transcript: `community--assistant-ui-elements-task-card` targets transcript
- RULE: state: is a plain string: working, waiting, done, failed or cancelled; the server sets it.
- RULE: The content block is the transcript; with none, the header is a disabled row with no chevron.
- RULE: with_actions holds small buttons (forms to the host's urls); with_result is a short result line.
- RULE: open: is the initial transcript state; toggleable: false fixes it and disables the header.
