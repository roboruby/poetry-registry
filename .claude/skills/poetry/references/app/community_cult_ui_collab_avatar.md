# community_cult_ui_collab_avatar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_collab_avatar (`cult_ui_collab_avatar`)

Class: Community::CultUiCollabAvatar::Component - BEM block `community-cult_ui_collab_avatar`.
- `color:` (string) - default "var(--primary)" - The tint, any CSS colour.
- `name:` (string) - required - The person's name; the initials come from it and it names the avatar for assistive technology.
- `size:` (integer) - default 24 - The width and height, in pixels.
- PART `cult-ui-collab-avatar` - The round avatar
- PART `cult-ui-collab-avatar-initials` - The initials, hidden from assistive technology
- RULE: name: is required; the avatar is an image named by it and shows its initials.
- RULE: color: is any CSS colour, a token by default; size: is a width in pixels.
