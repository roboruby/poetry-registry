# community_assistant_ui_elements_connection_state - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_connection_state (`assistant_ui_elements_connection_state`)

Class: Community::AssistantUiElementsConnectionState::Component - BEM block `community-assistant_ui_elements_connection_state`.
- `attempt:` (integer) - Reconnecting: the attempt number.
- `phase:` (string) - required - online, dropped, reconnecting or resumed.
- `resumed_tokens:` (integer) - Resumed: how many tokens arrived after the gap.
- `retry_url:` (string) - Dropped: the URL the Reconnect form posts to; without it the button is disabled.
- PART `assistant-ui-elements-connection-state` - The pill root | states: data-phase=dropped|reconnecting|resumed (the connection phase)
- PART `assistant-ui-elements-connection-state-icon` - The phase icon
- PART `assistant-ui-elements-connection-state-label` - The message
- PART `assistant-ui-elements-connection-state-retry` - The Reconnect button (dropped)
- PART `assistant-ui-elements-connection-state-meta` - The attempt or token count
- RULE: phase: is a plain string: online (renders nothing), dropped, reconnecting or resumed; it lands on data-phase.
- RULE: Reconnect is a form_with to retry_url:; with no retry_url the button renders disabled.
- RULE: attempt: shows in the reconnecting phase and resumed_tokens: in the resumed phase, only when given.
