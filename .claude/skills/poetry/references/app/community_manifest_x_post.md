# community_manifest_x_post - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_x_post (`manifest_x_post`)

Class: Community::ManifestXPost::Component - BEM block `community-manifest_x_post`.
- `data:` (any) - The post, a hash (see the rules); the demo post when omitted.
- PART `manifest-x-post` - The root
- PART `manifest-x-post-card` - The bordered card
- RULE: data: is a hash: author:, username: (no @), avatar: (a letter or an image URL), content:, time:, likes:, retweets:, replies:, views: (display strings), verified: (boolean).
- RULE: Omit data to show the demo post. The action row shows when any count is given.
