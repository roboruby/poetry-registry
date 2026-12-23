# community_astryx_component_chat_system_message - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_system_message (`astryx_component_chat_system_message`)

Class: Community::AstryxComponentChatSystemMessage::Component - BEM block `community-astryx_component_chat_system_message`.
Content block REQUIRED (the message: a short text or markup) - a blockless call raises.
- `variant:` (symbol) - one of default|divider, default "default" - default is a centred notice; divider puts a rule either side of the words.
Slots: icon (An icon before the words of a default message, which shows it at the caller's size (class: "astryx-component-icon-sm"). Not shown in a divider.).
- PART `astryx-component-chat-system-message` - The row; data-variant says which variant it is | states: data-variant=default|divider (always)
- PART `astryx-component-chat-system-message-icon` - The icon's box, before the words (default only)
- PART `astryx-component-chat-system-message-content` - The icon and the words in an inline row (default only)
- RULE: Use :divider for a date or a section break and :default for a factual notice; keep the text short.
- RULE: An icon is set with message.with_icon and never carries the meaning alone; the divider variant shows none.
