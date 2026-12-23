# community_lucide_animated_sun_moon - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_sun_moon (`lucide_animated_sun_moon`)

Class: Community::LucideAnimatedSunMoon::Component - BEM block `community-lucide_animated_sun_moon`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-sun-moon` - The inline root holding the svg
- PART `lucide-animated-sun-moon-moon` - The crescent, which wobbles about its centre
- PART `lucide-animated-sun-moon-ray-1` - One of the eight rays, which fades in after its turn
- PART `lucide-animated-sun-moon-ray-2` - One of the eight rays, which fades in after its turn
- PART `lucide-animated-sun-moon-ray-3` - One of the eight rays, which fades in after its turn
- PART `lucide-animated-sun-moon-ray-4` - One of the eight rays, which fades in after its turn
- PART `lucide-animated-sun-moon-ray-5` - One of the eight rays, which fades in after its turn
- PART `lucide-animated-sun-moon-ray-6` - One of the eight rays, which fades in after its turn
- PART `lucide-animated-sun-moon-ray-7` - One of the eight rays, which fades in after its turn
- PART `lucide-animated-sun-moon-ray-8` - One of the eight rays, which fades in after its turn
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
