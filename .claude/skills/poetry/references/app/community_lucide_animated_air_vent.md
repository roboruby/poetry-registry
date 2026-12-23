# community_lucide_animated_air_vent - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_air_vent (`lucide_animated_air_vent`)

Class: Community::LucideAnimatedAirVent::Component - BEM block `community-lucide_animated_air_vent`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-air-vent` - The inline root holding the svg
- PART `lucide-animated-air-vent-wind-right` - The right airflow curl, which redraws first
- PART `lucide-animated-air-vent-wind-left` - The left airflow curl, which redraws 0.2s later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
