# community_tool_ui_linkedin_post - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_linkedin_post (`tool_ui_linkedin_post`)

Class: Community::ToolUiLinkedinPost::Component - BEM block `community-tool_ui_linkedin_post`.
- `now:` (any) - The moment 'ago' counts from; defaults to the current time.
- `post:` (any) - required - The post, a hash (see the rules).
- PART `tool-ui-linkedin-post` - The root
- PART `tool-ui-linkedin-post-card` - The bordered card
- PART `tool-ui-linkedin-post-actions` - The Like and Share row
- WIRING root: `community--tool-ui-linkedin-post` registers
- WIRING more: `community--tool-ui-linkedin-post` actions expand on click; targets more
- WIRING full: `community--tool-ui-linkedin-post` targets full
- WIRING preview_text: `community--tool-ui-linkedin-post` targets short
- WIRING like: `community--tool-ui-linkedin-post` actions like on click
- WIRING share: `community--tool-ui-linkedin-post` actions share on click
- RULE: post: is a hash: author: {name:, avatar_url:, headline:} required; text:, media: {type: image or video, url:, alt:}, link_preview: {url:, title:, domain:, image_url:}, stats: {is_liked:} and created_at: (ISO 8601) optional.
- RULE: A link preview shows only when the post has no media.
