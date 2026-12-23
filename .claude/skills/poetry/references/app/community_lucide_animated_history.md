# community_lucide_animated_history - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_history (`lucide_animated_history`)

Class: Community::LucideAnimatedHistory::Component - BEM block `community-lucide_animated_history`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-history` - The inline root holding the svg
- PART `lucide-animated-history-arrow` - The counter-clockwise arrow, which swings back
- PART `lucide-animated-history-hour` - The hour hand, which turns a full circle backwards
- PART `lucide-animated-history-minute` - The minute hand, which turns back an eighth
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
