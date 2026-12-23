# community_lucide_animated_pause - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_pause (`lucide_animated_pause`)

Class: Community::LucideAnimatedPause::Component - BEM block `community-lucide_animated_pause`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-pause` - The inline root holding the svg
- PART `lucide-animated-pause-left-bar` - The left bar, which dips 2px and returns
- PART `lucide-animated-pause-right-bar` - The right bar, which dips 2px later and returns
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
