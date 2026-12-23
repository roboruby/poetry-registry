# community_assistant_ui_elements_question_flow - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_question_flow (`assistant_ui_elements_question_flow`)

Class: Community::AssistantUiElementsQuestionFlow::Component - BEM block `community-assistant_ui_elements_question_flow`.
- `choice:` (any) - The committed answers, {step_id => [ids]}; renders the receipt.
- `complete_label:` (string) - default "Submit" - The last step's confirm label (the others read Next).
- `complete_url:` (string) - Where the last step posts answers[<step_id>][]; without it the flow only displays.
- `default_value:` (any) - default {} - Answers selected at the start, {step_id => [ids]}.
- `error:` (string) - Why the answers were rejected; reopens the flow on its last step with the message.
- `steps:` (any) - default [] - The questions, in order.
- PART `assistant-ui-elements-question-flow` - The flow | states: data-state=receipt|open (receipt or open)
- PART `assistant-ui-elements-question-flow-step` - One step's question and options (data-step-id)
- PART `assistant-ui-elements-question-flow-toolbar` - The open flow's counter and Back row
- PART `assistant-ui-elements-question-flow-counter` - n of total
- PART `assistant-ui-elements-question-flow-back` - Back to the previous step
- PART `assistant-ui-elements-question-flow-progress` - The progress bar (role progressbar)
- PART `assistant-ui-elements-question-flow-progress-fill` - The progress bar's fill
- PART `assistant-ui-elements-question-flow-header` - A step's question and description
- PART `assistant-ui-elements-question-flow-question` - A step's question
- PART `assistant-ui-elements-question-flow-description` - A step's description
- PART `assistant-ui-elements-question-flow-answer` - One answered question in the receipt
- PART `assistant-ui-elements-question-flow-answer-question` - The receipt row's question
- PART `assistant-ui-elements-question-flow-answer-labels` - The receipt row's chosen labels
- WIRING root: `community--assistant-ui-elements-question-flow` registers; actions morphed on turbo:morph-element, ended on turbo:submit-end
- RULE: steps: is [{id:, question:, description:, options: [{id:, label:, description:, disabled:}], selection_mode:, min_selections:, max_selections:}]; ids are compared as strings.
- RULE: choice: ({step_id => [ids]}) renders the receipt; complete_url: renders the open flow; neither displays every step.
- RULE: The last step posts answers[<step_id>][] for every step to complete_url (the last list's own ids[] rides along); answer with a Turbo Stream replacing the flow by its id: with choice: on success or error: and default_value: on a rejection.
