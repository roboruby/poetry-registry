# community_manifest_message_bubble - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_message_bubble (`manifest_message_bubble`)

Class: Community::ManifestMessageBubble::Component - BEM block `community-manifest_message_bubble`.
- `audio_src:` (string) - The voice message's audio file.
- `author:` (string) - The sender's name, the avatar's accessible name.
- `avatar_fallback:` (string) - The letter shown when there is no avatar image. Without it no avatar renders.
- `avatar_url:` (string) - The sender's avatar image; the fallback letter shows without it or if it fails.
- `duration:` (string) - The voice message's length, as shown ("0:42").
- `image:` (string) - The shared photo's URL (variant: :image).
- `own:` (boolean) - default false - The viewer's own message: right-aligned in the primary colour, no avatar.
- `reactions:` (any) - default [] - The reactions so far: an array of { emoji:, count: } hashes.
- `status:` (symbol) - one of sent|delivered|read - Delivery on your own messages: sent, delivered or read.
- `text:` (string) - The message text; on an image, its caption.
- `time:` (string) - When it was sent, as shown ("10:30 AM").
- `variant:` (symbol) - one of text|image|voice|reactions, default "text" - The bubble: text, image, voice or reactions.
- PART `manifest-message-bubble` - The row: avatar and message column
- PART `manifest-message-bubble-body` - The bubble itself
- PART `manifest-message-bubble-meta` - The time and the delivery tick
- PART `manifest-message-bubble-reactions` - The reaction chips and the picker
- PART `manifest-message-bubble-player` - The voice message's play button, progress and clock
- WIRING root: `community--manifest-message-bubble` registers; actions pick on poetry:menu:select, remorph on turbo:morph-element
- WIRING audio: `community--manifest-message-bubble` actions timeUpdate on timeupdate, ended on ended; targets audio
- WIRING play: `community--manifest-message-bubble` actions toggle on click; targets play
- WIRING progress: `community--manifest-message-bubble` targets progress
- WIRING clock: `community--manifest-message-bubble` targets clock
- WIRING reaction: `community--manifest-message-bubble` actions react on click; targets reaction
- WIRING picker: `community--manifest-message-bubble` targets picker
- RULE: variant: picks the bubble: :text, :image (image: plus an optional text: caption), :voice (duration:, audio_src:) or :reactions (reactions:).
- RULE: own: true is the viewer's own message: right-aligned, primary colour, no avatar, and status: shows its tick.
- RULE: Reacting dispatches community--manifest-message-bubble:react with { emoji, reacted }; persist it from a listener.
