# community_tool_ui_instagram_post - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_instagram_post (`tool_ui_instagram_post`)

Class: Community::ToolUiInstagramPost::Component - BEM block `community-tool_ui_instagram_post`.
- `action_url:` (string) - Where the like and share buttons post; without it they are plain buttons.
- `author_name:` (string) - required - The author's name, used for the avatar's alt text.
- `avatar_url:` (string) - required - The avatar image address.
- `created_at:` (any) - When it was posted: a Time or an ISO 8601 string, shown as 3h, 2d, 1w.
- `handle:` (string) - required - The author's handle.
- `id:` (string) - The post's id, written to data-tool-ui-id.
- `liked:` (boolean) - default false - Shows the like button filled.
- `media:` (any) - Hashes with type (image or video), url and alt.
- `text:` (string) - The caption.
- `verified:` (boolean) - default false - Shows the verified badge.
- PART `tool-ui-instagram-post` - The wrapper around the card
- PART `tool-ui-instagram-post-header` - The author row
- PART `tool-ui-instagram-post-media` - The photo grid
- PART `tool-ui-instagram-post-actions` - The like and share buttons
- RULE: media: is a list of hashes with type (image or video), url and alt; only the first four are shown.
- RULE: action_url: must be http, https or a relative path; the buttons post action=like or action=share to it.
