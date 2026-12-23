# community_lucide_animated_sunset - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_sunset (`lucide_animated_sunset`)

Class: Community::LucideAnimatedSunset::Component - BEM block `community-lucide_animated_sunset`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-sunset` - The inline root holding the svg
- PART `lucide-animated-sunset-arrow` - The arrow's two strokes, which bob down a pixel and back
- PART `lucide-animated-sunset-ray-1` - One of the five rays (the horizon line is the last), which fades in after its turn
- PART `lucide-animated-sunset-ray-2` - One of the five rays (the horizon line is the last), which fades in after its turn
- PART `lucide-animated-sunset-ray-3` - One of the five rays (the horizon line is the last), which fades in after its turn
- PART `lucide-animated-sunset-ray-4` - One of the five rays (the horizon line is the last), which fades in after its turn
- PART `lucide-animated-sunset-ray-5` - One of the five rays (the horizon line is the last), which fades in after its turn
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
