# community_tool_ui_question_flow - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_question_flow (`tool_ui_question_flow`)

Class: Community::ToolUiQuestionFlow::Component - BEM block `community-tool_ui_question_flow`.
- `back:` (boolean) - default false - Progressive mode: show Back (from step 2), which dispatches :back.
- `choice:` (any) - Receipt mode: { title:, summary: [{ label:, value: }] }.
- `default_value:` (any) - Progressive mode: the ids selected on first render.
- `description:` (string) - Progressive mode: a line under the question.
- `items:` (any) - default [] - Progressive mode: the options as { id:, label:, description:, disabled: } hashes.
- `selection_mode:` (symbol) - one of single|multi, default "single" - Progressive mode: single or multi.
- `step:` (integer) - default 1 - Progressive mode: this step's number (from 1).
- `steps:` (any) - Upfront mode: a list of { id:, title:, description:, selection_mode:, items: } steps walked in the browser.
- `title:` (string) - Progressive mode: the question.
- PART `tool-ui-question-flow` - The root (role=form, or role=status as a receipt)
- PART `tool-ui-question-flow-step` - One step's body: its question and listbox; data-enter and data-exit ride it while it slides
- PART `tool-ui-question-flow-option` - One option row (role=option), aria-selected when chosen
- PART `tool-ui-question-flow-receipt` - The summary card of a finished flow
- WIRING root: `community--tool-ui-question-flow` registers; values total
- WIRING step_label: `community--tool-ui-question-flow` targets label
- WIRING progress: `community--tool-ui-question-flow` targets progress
- WIRING segment_fill: `community--tool-ui-question-flow` targets segment
- WIRING step: `community--tool-ui-question-flow` targets step
- WIRING listbox: `community--tool-ui-question-flow` actions key on keydown
- WIRING option: `community--tool-ui-question-flow` actions toggle on click, focused on focus; targets option
- WIRING back: `community--tool-ui-question-flow` actions back on click; targets back
- WIRING next: `community--tool-ui-question-flow` actions next on click; targets next
- WIRING next_label: `community--tool-ui-question-flow` targets nextLabel
- RULE: Upfront: steps: is a list of { id:, title:, description:, selection_mode:, items: [{ id:, label:, description:, disabled: }] }.
- RULE: Progressive: step:, title:, description:, items:, selection_mode:, default_value:, back:; Next dispatches :select with { value }.
- RULE: Receipt: choice: { title:, summary: [{ label:, value: }] } renders the finished summary from the server.
- RULE: The component only dispatches community--tool-ui-question-flow:select, :back, :step-change and :complete; the host page posts them.
