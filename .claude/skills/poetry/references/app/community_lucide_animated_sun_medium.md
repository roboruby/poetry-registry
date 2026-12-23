# community_lucide_animated_sun_medium - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_sun_medium (`lucide_animated_sun_medium`)

Class: Community::LucideAnimatedSunMedium::Component - BEM block `community-lucide_animated_sun_medium`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-sun-medium` - The inline root holding the svg
- PART `lucide-animated-sun-medium-ray-1` - One of the eight short rays, which fades in after its turn
- PART `lucide-animated-sun-medium-ray-2` - One of the eight short rays, which fades in after its turn
- PART `lucide-animated-sun-medium-ray-3` - One of the eight short rays, which fades in after its turn
- PART `lucide-animated-sun-medium-ray-4` - One of the eight short rays, which fades in after its turn
- PART `lucide-animated-sun-medium-ray-5` - One of the eight short rays, which fades in after its turn
- PART `lucide-animated-sun-medium-ray-6` - One of the eight short rays, which fades in after its turn
- PART `lucide-animated-sun-medium-ray-7` - One of the eight short rays, which fades in after its turn
- PART `lucide-animated-sun-medium-ray-8` - One of the eight short rays, which fades in after its turn
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
