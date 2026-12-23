# community_assistant_ui_elements_chat_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_chat_panel (`assistant_ui_elements_chat_panel`)

Class: Community::AssistantUiElementsChatPanel::Component - BEM block `community-assistant_ui_elements_chat_panel`.
- `messages:` (any) - default [] - Messages [{id:, role:, parts:, status:}].
- `placeholder:` (string) - required - The composer's placeholder text.
- `typing:` (boolean) - default false - Show the typing dots.
- `url:` (string) - Where the send button posts; without it the button is disabled.
- PART `assistant-ui-elements-chat-panel-messages` - The scrolling message list
- PART `assistant-ui-elements-chat-panel-message` - One message | states: data-role=user|assistant (the message's role)
- PART `assistant-ui-elements-chat-panel-typing` - The typing dots
- PART `assistant-ui-elements-chat-panel-composer` - The composer pill
- WIRING root: `community--assistant-ui-elements-chat-panel` registers
- RULE: messages: is [{id:, role: "user" | "assistant", parts: [{type: "text", text:}], status:}]; each root is #message_<id>.
- RULE: typing: true, or a last assistant message with status "running" and no text, shows the dots.
- RULE: url: is where the send button posts; without it the button is disabled.
