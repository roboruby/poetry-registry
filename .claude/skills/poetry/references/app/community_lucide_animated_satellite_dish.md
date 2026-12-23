# community_lucide_animated_satellite_dish - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_satellite_dish (`lucide_animated_satellite_dish`)

Class: Community::LucideAnimatedSatelliteDish::Component - BEM block `community-lucide_animated_satellite_dish`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-satellite-dish` - The inline root holding the svg
- PART `lucide-animated-satellite-dish-svg` - The svg, which dips and tilts as a whole
- PART `lucide-animated-satellite-dish-arc-inner` - The inner arc that fades out and springs back
- PART `lucide-animated-satellite-dish-arc-outer` - The outer arc that fades out and springs back
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
