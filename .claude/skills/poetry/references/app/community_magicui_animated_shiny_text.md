# community_magicui_animated_shiny_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_animated_shiny_text (`magicui_animated_shiny_text`)

Class: Community::MagicuiAnimatedShinyText::Component - BEM block `community-magicui_animated_shiny_text`.
- `shimmer_width:` (integer) - default 100 - Width of the glare in pixels.
- PART `magicui-animated-shiny-text` - The shimmering span
- RULE: Wrap short text only (a badge line, a heading); shimmer_width: is the glare's width in pixels.
- RULE: The text stays fully readable when motion is off.
