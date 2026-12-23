# community_tool_ui_x_post - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_x_post (`tool_ui_x_post`)

Class: Community::ToolUiXPost::Component - BEM block `community-tool_ui_x_post`.
- `action_url:` (string) - Where the like and share buttons post; without it they are plain buttons.
- `author_name:` (string) - required - The author's name.
- `avatar_url:` (string) - required - The avatar image address.
- `created_at:` (any) - A Time or an ISO 8601 string, shown as 3h, 2d, 1w.
- `handle:` (string) - required - The author's handle, without the @.
- `id:` (string) - The post's id, written to data-tool-ui-id.
- `liked:` (boolean) - default false - Shows the like button in its liked colour.
- `likes:` (integer) - The like count; omit to show none.
- `link_preview:` (any) - A hash with url, title, description, image_url and domain.
- `media:` (any) - A hash with type (image or video), url, alt and aspect_ratio.
- `quoted_post:` (any) - A hash for a quoted post: author_name, handle, avatar_url, verified, text, created_at, media.
- `text:` (string) - The post text.
- `verified:` (boolean) - default false - Shows the verified badge.
- PART `tool-ui-x-post` - The wrapper around the card
- PART `tool-ui-x-post-media` - The image or video
- PART `tool-ui-x-post-actions` - The like and share buttons
- RULE: media: is a hash with type (image or video), url, alt and optional aspect_ratio (1:1, 4:3, 16:9).
- RULE: quoted_post: is a hash with author_name, handle, avatar_url, verified, text, created_at and media (url, alt); when present the link preview is not shown.
- RULE: link_preview: and action_url: must be http, https or a relative path; the buttons post action=like or action=share to action_url.
