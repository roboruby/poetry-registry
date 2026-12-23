# community_cult_ui_illustration_comment_bubble - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_illustration_comment_bubble (`cult_ui_illustration_comment_bubble`)

Class: Community::CultUiIllustrationCommentBubble::Component - BEM block `community-cult_ui_illustration_comment_bubble`.
- `color:` (string) - default "var(--primary)" - The avatar ring's colour, any CSS colour, at 40%.
- `device_icons:` (any) - default [] - Glyphs at the right of the header: phone, compass, desktop, chrome.
- `image_url:` (string) - The avatar photo's address; the initials show when it is omitted.
- `user:` (string) - required - The commenter's name; it names the avatar and gives its initials.
Slots: cursor (Drawn after the body, inside the bubble: an illustration cursor.).
- PART `cult-ui-illustration-comment-bubble` - The bubble
- PART `cult-ui-illustration-comment-bubble-header` - The avatar, name and device glyphs
- PART `cult-ui-illustration-comment-bubble-avatar` - The round avatar, ringed in the colour
- PART `cult-ui-illustration-comment-bubble-body` - The comment text
- RULE: user: names the commenter; the block is the comment text, and a <code> in it is drawn as a chip.
- RULE: device_icons: is an array of phone, compass, desktop or chrome. image_url: is the avatar photo; with none the avatar shows initials.
- RULE: with_cursor { ... } places an illustration cursor after the body. color: is any CSS colour for the avatar ring.
