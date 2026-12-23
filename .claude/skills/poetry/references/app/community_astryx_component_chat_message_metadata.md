# community_astryx_component_chat_message_metadata - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_message_metadata (`astryx_component_chat_message_metadata`)

Class: Community::AstryxComponentChatMessageMetadata::Component - BEM block `community-astryx_component_chat_message_metadata`.
- `status:` (symbol) - one of sending|sent|delivered|read|error - The delivery status: sending, sent, delivered, read or error.
- `timestamp:` (any) - The time: text or markup, at the start of the row.
- PART `astryx-component-chat-message-metadata` - The row (renders nothing when empty); it reverses inside a user's chat message
- PART `astryx-component-chat-message-metadata-status` - The status: its icon and label | states: data-status=sending|sent|delivered|read|error (when status: is set)
- RULE: Put it in a bubble's metadata slot (bubble.with_metadata) or a chat message's: the sender is read from the message.
- RULE: timestamp: is the time as text; the block is the footer (a model name, icon buttons with their own labels).
- RULE: A status needs no label of its own: it shows its icon and word, and names itself "Message <status>".
