# community_magicui_avatar_circles - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_avatar_circles (`magicui_avatar_circles`)

Class: Community::MagicuiAvatarCircles::Component - BEM block `community-magicui_avatar_circles`.
- `count_href:` (string) - Makes the +N circle a link to this URL.
- `num_people:` (integer) - default 0 - How many more people there are; shown as a +N circle when above zero.
- `people:` (any) - default [] - The people shown: an array of { image_url:, profile_url: } hashes.
- PART `magicui-avatar-circles` - The overlapping row
- PART `magicui-avatar-circles-avatar` - One avatar image
- PART `magicui-avatar-circles-count` - The +N overflow circle
- RULE: people: is an array of hashes with image_url: and profile_url:; num_people: is the count of people not shown, and the +N circle appears only above zero.
- RULE: Avatar images are never bundled: pass image URLs.
