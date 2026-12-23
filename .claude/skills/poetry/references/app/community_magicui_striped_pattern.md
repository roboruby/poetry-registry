# community_magicui_striped_pattern - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_striped_pattern (`magicui_striped_pattern`)

Class: Community::MagicuiStripedPattern::Component - BEM block `community-magicui_striped_pattern`.
- `direction:` (string) - one of left|right, default "left" - Which way the stripes lean: left or right.
- `height:` (integer) - default 10 - The tile's height, in pixels.
- `width:` (integer) - default 10 - The tile's width, in pixels.
- PART `magicui-striped-pattern` - The SVG that fills its parent
- RULE: Place it inside a parent with position relative (and overflow-hidden for rounded corners); it fills the parent.
- RULE: Tint it with a text color class; width: and height: set the tile size in pixels.
