# community_assistant_ui_elements_message_queue - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_message_queue (`assistant_ui_elements_message_queue`)

Class: Community::AssistantUiElementsMessageQueue::Component - BEM block `community-assistant_ui_elements_message_queue`.
- `cancel_url:` (string) - default nil - DELETE target for removing a queued message; absent hides the buttons.
- `queued:` (any) - default [] - Waiting messages {id:, text:}, in order.
- `running:` (any) - default "" - Text of the message being worked on.
- PART `assistant-ui-elements-message-queue` - The queue root
- PART `assistant-ui-elements-message-queue-running` - The running card
- PART `assistant-ui-elements-message-queue-live` - The pulsing live dot
- PART `assistant-ui-elements-message-queue-summary` - The queued count row
- PART `assistant-ui-elements-message-queue-list` - The queued list
- PART `assistant-ui-elements-message-queue-item` - One queued message
- PART `assistant-ui-elements-message-queue-cancel` - A remove button
- RULE: queued: are hashes {id:, text:}; each item's DOM id is queued_message_<id>.
- RULE: cancel_url: absent renders no remove buttons; present, each is a DELETE form with a hidden message_id.
