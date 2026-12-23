# community_astryx_component_chat_message - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_message (`astryx_component_chat_message`)

Class: Community::AstryxComponentChatMessage::Component - BEM block `community-astryx_component_chat_message`.
Content block REQUIRED (the message body: bubbles, tool calls, images or text) - a blockless call raises.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - The avatar's gap (6, 8 or 12px, with an avatar) and the gap between the body's children (2, 4 or 6px).
- `sender:` (symbol) - one of assistant|user|system, required - Who sent it: assistant (start side), user (end side) or system (centred, no avatar, name or metadata).
- `name:` (string) - The sender's name above the body, which labels the message. Not shown for a system message.
Slots: avatar (The sender's avatar beside the column, at the top of the row. Not shown for a system message.), metadata (Below the body: a time, a status or the model that answered. Not shown for a system message.).
- PART `astryx-component-chat-message` - The <article>, named by the visible name or by "Message from <sender>"; Poetry's message row is its child | states: data-sender=assistant|user|system (always); data-density=compact|balanced|spacious (always)
- PART `astryx-component-chat-message-name` - The sender's name inside Poetry's message-header, the target of the article's aria-labelledby
- PART `astryx-component-chat-message-body` - The block's content in a column, aligned to the sender's side
- RULE: sender: is required: :assistant sits at the start, :user at the end, :system centred with no avatar, name or metadata.
- RULE: The block is the body: bubbles, tool calls, images or text. Raw content sits flush with the column's edge.
- RULE: name: labels the message for assistive tech; without one it is "Message from <sender>".
- RULE: with_avatar takes the sender's avatar; with_metadata takes the time or status line, shown as given.
