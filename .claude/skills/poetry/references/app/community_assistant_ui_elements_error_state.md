# community_assistant_ui_elements_error_state - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_error_state (`assistant_ui_elements_error_state`)

Class: Community::AssistantUiElementsErrorState::Component - BEM block `community-assistant_ui_elements_error_state`.
- `detail:` (string) - required - The line under it.
- `retry_url:` (string) - The URL the Retry form posts to; without it the button is disabled.
- `retrying:` (boolean) - default false - Show the Retrying status instead of the alert.
- `title:` (string) - required - The headline.
- PART `assistant-ui-elements-error-state` - The root | states: data-state=error|retrying (the view shown)
- PART `assistant-ui-elements-error-state-error` - The alert view
- PART `assistant-ui-elements-error-state-retrying` - The Retrying view
- PART `assistant-ui-elements-error-state-icon` - The alert icon
- PART `assistant-ui-elements-error-state-title` - The title
- PART `assistant-ui-elements-error-state-detail` - The detail
- PART `assistant-ui-elements-error-state-retry` - The Retry button
- PART `assistant-ui-elements-error-state-spinner` - The Retrying spinner
- WIRING root: `community--assistant-ui-elements-error-state` registers (if swappable?); actions retry on submit (if swappable?), morphed on turbo:morph-element (if swappable?)
- WIRING error_view: `community--assistant-ui-elements-error-state` targets errorView
- WIRING retrying_view: `community--assistant-ui-elements-error-state` targets retryingView
- RULE: retrying: true renders only the Retrying status (role status); otherwise the alert (role alert).
- RULE: Retry is a form_with to retry_url:; with no retry_url the button renders disabled.
- RULE: With retry_url the Retrying view is also rendered, hidden; the controller shows it on submit.
