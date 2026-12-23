# community_assistant_ui_elements_feedback_dialog - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_feedback_dialog (`assistant_ui_elements_feedback_dialog`)

Class: Community::AssistantUiElementsFeedbackDialog::Component - BEM block `community-assistant_ui_elements_feedback_dialog`.
- `note:` (string) - default "" - The note field's text.
- `reasons:` (any) - default [] - The reason labels.
- `selected:` (any) - default [] - The reasons already chosen.
- `sent:` (boolean) - default false - True once the feedback is sent.
- `url:` (string) - Where the form posts; without it the card is read only.
- PART `assistant-ui-elements-feedback-dialog` - The card | states: data-sent=true|false (sent)
- PART `assistant-ui-elements-feedback-dialog-status` - The always-mounted live region (role status)
- PART `assistant-ui-elements-feedback-dialog-heading` - The "What went wrong?" title
- PART `assistant-ui-elements-feedback-dialog-reasons` - The row of reason pills
- PART `assistant-ui-elements-feedback-dialog-reason` - One reason pill
- PART `assistant-ui-elements-feedback-dialog-note` - The note textarea
- PART `assistant-ui-elements-feedback-dialog-submit` - The Send feedback button
- WIRING root: `community--assistant-ui-elements-feedback-dialog` registers; actions submitted on submit, morphed on turbo:morph-element
- RULE: reasons: is a list of strings; selected: the ones checked; note: the textarea's text.
- RULE: url: makes it a POST form (reasons[], note); without it the card is read only.
- RULE: sent: true renders the thank-you line alone; re-render with it from the form's Turbo Stream.
