# community_manifest_post_detail - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_post_detail (`manifest_post_detail`)

Class: Community::ManifestPostDetail::Component - BEM block `community-manifest_post_detail`.
- `data:` (any) - The post, its HTML content and related posts (see the rules); the demo when omitted.
- `display_mode:` (symbol) - one of inline|pip|fullscreen, default "inline" - inline, pip or fullscreen.
- `read_url:` (string) - Where the Read button and the expand control go.
- `show_author:` (boolean) - default true - Shows the author's name and avatar.
- `show_cover:` (boolean) - default true - Shows the cover image.
- PART `manifest-post-detail` - The root
- PART `manifest-post-detail-card` - The inline or picture-in-picture card
- PART `manifest-post-detail-article` - The fullscreen article
- PART `manifest-post-detail-content` - The sanitized HTML body
- PART `manifest-post-detail-related` - The related posts list
- RULE: data: is a hash: post: { title:, excerpt:, cover_image:, category:, author: { name:, avatar: }, published_at: (ISO date), read_time:, tags: [] }, content: (HTML; sanitized to an allowlist) and related_posts: (posts with url:). camelCase keys work too. Omit data for the demo.
- RULE: display_mode: :inline (default) and :pip are compact cards with truncated text; :fullscreen is the whole article with related posts.
- RULE: read_url: is where Read and the expand control go; without it they are inert buttons.
