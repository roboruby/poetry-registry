# community_lucide_animated_wind_arrow_down - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_wind_arrow_down (`lucide_animated_wind_arrow_down`)

Class: Community::LucideAnimatedWindArrowDown::Component - BEM block `community-lucide_animated_wind_arrow_down`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-wind-arrow-down` - The inline root holding the svg
- PART `lucide-animated-wind-arrow-down-wind-low` - The lower wind line, which draws in from the right
- PART `lucide-animated-wind-arrow-down-wind-high` - The upper wind line, which draws in after the lower
- PART `lucide-animated-wind-arrow-down-arrow-shaft` - The arrow shaft, which drops in
- PART `lucide-animated-wind-arrow-down-arrow-head` - The arrow head, which drops in
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
