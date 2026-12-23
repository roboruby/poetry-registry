# community_manifest_instagram_post - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_instagram_post (`manifest_instagram_post`)

Class: Community::ManifestInstagramPost::Component - BEM block `community-manifest_instagram_post`.
- `author:` (string) - The author's username.
- `avatar:` (string) - A letter shown in the story ring, or an image address.
- `caption:` (string) - The caption.
- `image:` (string) - The photo's address.
- `likes:` (string) - The formatted like count, like 2,847.
- `time:` (string) - How long ago it was posted, like 2h.
- `verified:` (boolean) - default false - Shows the verified badge.
- PART `manifest-instagram-post` - The bordered card
- PART `manifest-instagram-post-header` - The author row: avatar, name, badge and menu
- PART `manifest-instagram-post-media` - The square photo
- PART `manifest-instagram-post-actions` - The like, comment, share and save icons
- RULE: likes: and time: are shown as given; format them before passing ("2,847", "2h").
- RULE: avatar: is one letter, or an image address (http, https or a path).
