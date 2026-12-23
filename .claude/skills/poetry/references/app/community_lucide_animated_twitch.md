# community_lucide_animated_twitch - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_twitch (`lucide_animated_twitch`)

Class: Community::LucideAnimatedTwitch::Component - BEM block `community-lucide_animated_twitch`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-twitch` - The inline root holding the svg
- PART `lucide-animated-twitch-frame` - The frame, which draws in
- PART `lucide-animated-twitch-line-1` - The first line, which draws in
- PART `lucide-animated-twitch-line-2` - The second line, which draws in
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
