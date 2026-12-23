# community_astryx_component_chat_tokenized_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_tokenized_text (`astryx_component_chat_tokenized_text`)

Class: Community::AstryxComponentChatTokenizedText::Component - BEM block `community-astryx_component_chat_tokenized_text`.
- `text:` (string) - The message text holding the serialized token values; escaped, never trusted as markup.
- `tokens:` (any) - default [] - Token definitions: { value:, label:, variant:, icon: } for a badge, { value:, custom: true } or { value:, render: proc } for caller content.
- PART `astryx-component-chat-tokenized-text` - The inline root
- PART `astryx-component-chat-tokenized-text-token` - The inline box, one line tall, around each token
- RULE: tokens: is a list of hashes: { value:, label:, variant:, icon: } for a badge, { value:, custom: true } (or render: a proc) for one the block draws.
- RULE: Reuse the composer's token definitions here so serialized values and visible labels agree; keep values non-empty and stable.
- RULE: The words around a token stay in the message: never rely on a token's label alone for meaning.
