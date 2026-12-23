# community_assistant_ui_elements_mobile_composer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_mobile_composer (`assistant_ui_elements_mobile_composer`)

Class: Community::AssistantUiElementsMobileComposer::Component - BEM block `community-assistant_ui_elements_mobile_composer`.
- `action_url:` (string) - Where a chip posts its action (param action); chips are disabled without it.
- `actions:` (any) - default [] - Action chips, as strings.
- `attachable:` (boolean) - default false - Enables the plus button, which dispatches :attach.
- `keyboard_open:` (boolean) - default false - The keyboard is up: the hint replaces the chips and the home bar.
- `running:` (boolean) - default false - A reply is running: the round button is Stop.
- `send_url:` (string) - Where the form posts the message (param message).
- `stop_url:` (string) - Where Stop posts while running.
- `value:` (string) - default "" - The field's text.
- PART `assistant-ui-elements-mobile-composer` - The composer | states: data-keyboard-open, data-running
- PART `assistant-ui-elements-mobile-composer-actions` - The chip row (closed keyboard only)
- PART `assistant-ui-elements-mobile-composer-action` - An action chip
- PART `assistant-ui-elements-mobile-composer-attach` - The plus button
- PART `assistant-ui-elements-mobile-composer-field` - The field's surface
- PART `assistant-ui-elements-mobile-composer-input` - The message input
- PART `assistant-ui-elements-mobile-composer-mic` - The mic, shown while the field is empty
- PART `assistant-ui-elements-mobile-composer-send` - Send or Stop | states: data-mode=send|stop
- PART `assistant-ui-elements-mobile-composer-home-bar` - The home indicator (closed keyboard only)
- PART `assistant-ui-elements-mobile-composer-hint` - "return to send" (open keyboard only)
- WIRING root: `community--assistant-ui-elements-mobile-composer` registers
- RULE: value: is the field's text, keyboard_open: the host's keyboard state, running: a reply is streaming.
- RULE: actions: are plain strings, posted as "action" to action_url:; disabled chips without it.
- RULE: send_url: takes the "message" field; stop_url: is Stop while running; no round button without either.
- RULE: attachable: true enables the plus button, which only dispatches :attach for the host's own picker.
