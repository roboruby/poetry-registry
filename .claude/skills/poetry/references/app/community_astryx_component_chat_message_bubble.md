# community_astryx_component_chat_message_bubble - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_message_bubble (`astryx_component_chat_message_bubble`)

Class: Community::AstryxComponentChatMessageBubble::Component - BEM block `community-astryx_component_chat_message_bubble`.
Content block REQUIRED (the bubble's content: text or any markup) - a blockless call raises.
- `variant:` (symbol) - one of filled|ghost, default "filled" - filled paints the sender's surface; ghost has no fill and no block padding.
- `group:` (symbol) - one of first|middle|last - Position in a run of bubbles from one sender: first, middle or last. Tightens the corners on the sender's side.
- `name:` (string) - The sender's name above the bubble, aligned with its text. Moves a message's avatar down to line up with it.
- `width:` (any) - The bubble's width: a number of pixels, a length ("100%", "20rem") or a keyword. Replaces the default cap of max(80%, 280px).
Slots: metadata (A line below the bubble, aligned with its text (a time, a status). Shown as given.).
- PART `astryx-component-chat-message-bubble` - The wrapper (display: contents) holding the name row, the bubble and the metadata row | states: data-variant=filled|ghost (always); data-group=first|middle|last (when group: is set); data-astryx-component-chat-message-bubble-width (set when width: is given: the name of its <style> block)
- PART `astryx-component-chat-message-bubble-name` - The name row above the bubble (data-chat-name)
- PART `astryx-component-chat-message-bubble-surface` - Poetry's bubble, the filled or ghost surface
- PART `astryx-component-chat-message-bubble-metadata` - The metadata row below the bubble
- RULE: Put it inside astryx_component_chat_message: the message's sender and density style it.
- RULE: Put name: on the first bubble of a message and the metadata on its last.
- RULE: variant: :ghost with width: "100%" lets custom content span the message column.
