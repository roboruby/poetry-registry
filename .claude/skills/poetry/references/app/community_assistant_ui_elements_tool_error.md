# community_assistant_ui_elements_tool_error - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_tool_error (`assistant_ui_elements_tool_error`)

Class: Community::AssistantUiElementsToolError::Component - BEM block `community-assistant_ui_elements_tool_error`.
- `attempt:` (integer) - required - The attempt that failed.
- `id:` (string) - default nil - DOM id for the card.
- `max_attempts:` (integer) - required - How many attempts are allowed.
- `message:` (string) - required - The error message.
- `name:` (string) - required - The tool's name.
- `retry_url:` (string) - default nil - POST target for Retry.
- `retrying:` (boolean) - default false - A retry is running: Retry disables and spins.
- `skip_url:` (string) - default nil - POST target for Skip; absent disables it.
- `target:` (string) - required - What the call was aimed at (a URL, a command).
- PART `assistant-ui-elements-tool-error` - The card (data-retrying, data-exhausted) | states: data-retrying=true|false (always); data-exhausted=true|false (always; true once attempt has reached max_attempts)
- PART `assistant-ui-elements-tool-error-icon` - The alert icon
- PART `assistant-ui-elements-tool-error-name` - The tool name
- PART `assistant-ui-elements-tool-error-target` - The target
- PART `assistant-ui-elements-tool-error-attempt` - The attempt count
- PART `assistant-ui-elements-tool-error-message` - The error message
- PART `assistant-ui-elements-tool-error-skip` - The skip button
- PART `assistant-ui-elements-tool-error-retry` - The retry button
- WIRING root: `community--assistant-ui-elements-tool-error` registers; actions submitted on submit, ended on turbo:submit-end, morphed on turbo:morph-element
- RULE: retry_url: and skip_url: receive a POST; absent, Retry is an inert button and Skip is disabled.
- RULE: retrying: is the server's state; answer the retry POST with a Turbo Stream replacing the card (its id: option).
- RULE: Retry is disabled and dimmed when attempt: has reached max_attempts:; raise max_attempts: to offer another try.
