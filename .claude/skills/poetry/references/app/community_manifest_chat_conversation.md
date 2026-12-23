# community_manifest_chat_conversation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_chat_conversation (`manifest_chat_conversation`)

Class: Community::ManifestChatConversation::Component - BEM block `community-manifest_chat_conversation`.
- `messages:` (any) - default [] - The messages, oldest first: hashes of content, type, image, author, avatar_fallback, avatar_url, time, own and status.
- PART `manifest-chat-conversation` - The card holding the messages
- RULE: messages: is an array of hashes: content, type (:text, the default, or :image with image:), author, avatar_fallback, avatar_url, time, own (true for the viewer's) and status (:sent, :delivered, :read).
- RULE: An image message's content: is its caption.
