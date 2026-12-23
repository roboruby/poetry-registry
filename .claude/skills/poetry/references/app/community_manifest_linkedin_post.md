# community_manifest_linkedin_post - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_linkedin_post (`manifest_linkedin_post`)

Class: Community::ManifestLinkedinPost::Component - BEM block `community-manifest_linkedin_post`.
- `data:` (any) - The post, a hash (see the rules); the demo post when omitted.
- `max_lines:` (integer) - default 3 - Lines of text shown before the rest folds behind ...more.
- PART `manifest-linkedin-post` - The root
- PART `manifest-linkedin-post-card` - The bordered card
- WIRING root: `community--manifest-linkedin-post` registers
- WIRING content: `community--manifest-linkedin-post` targets content
- WIRING more: `community--manifest-linkedin-post` actions expand on click; targets more
- RULE: data: is a hash: author:, headline:, avatar: (a letter or an image URL), content: (hashtags and URLs are highlighted), time:, image: (URL), reactions:, comments:, reposts: (display strings), top_reactions: (up to 3 of like, celebrate, support, love, insightful, funny), post_url:, repost_url:.
- RULE: Omit data to show the demo post. The Repost footer shows only with repost_url.
