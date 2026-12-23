# community_assistant_ui_elements_shared_conversation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_shared_conversation (`assistant_ui_elements_shared_conversation`)

Class: Community::AssistantUiElementsSharedConversation::Component - BEM block `community-assistant_ui_elements_shared_conversation`.
- `continue_url:` (string) - default nil - POST target for continuing in your own chat.
- `id:` (string) - default nil - DOM id of the root.
- `shared_at:` (string) - default "" - When it was shared, as text.
- `shared_by:` (string) - default "" - Who shared it.
- `title:` (string) - default "" - The conversation's title.
- `turns:` (any) - default [] - Turns {id:, role:, text:}, in order.
- PART `assistant-ui-elements-shared-conversation` - The card root
- PART `assistant-ui-elements-shared-conversation-header` - The title row
- PART `assistant-ui-elements-shared-conversation-title` - The title
- PART `assistant-ui-elements-shared-conversation-meta` - The shared by line
- PART `assistant-ui-elements-shared-conversation-turns` - The turns
- PART `assistant-ui-elements-shared-conversation-turn` - One turn
- PART `assistant-ui-elements-shared-conversation-footer` - The footer
- PART `assistant-ui-elements-shared-conversation-continue` - The continue button
- RULE: turns: are hashes {id:, role:, text:}, role "user" or "assistant"; each turn's DOM id is turn_<id>.
- RULE: continue_url: absent renders the button as type=button with no form; present, it is a POST form.
