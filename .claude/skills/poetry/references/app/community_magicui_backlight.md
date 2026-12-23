# community_magicui_backlight - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_backlight (`magicui_backlight`)

Class: Community::MagicuiBacklight::Component - BEM block `community-magicui_backlight`.
- `blur:` (integer) - default 20 - The glow's blur radius (stdDeviation), in pixels.
- PART `magicui-backlight` - The root wrapping the filter and the content
- PART `magicui-backlight-content` - The box the glow filter applies to
- RULE: Wrap one media element (img, video, svg); blur: is the glow's spread in pixels.
