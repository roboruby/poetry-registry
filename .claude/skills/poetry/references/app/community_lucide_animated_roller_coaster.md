# community_lucide_animated_roller_coaster - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_roller_coaster (`lucide_animated_roller_coaster`)

Class: Community::LucideAnimatedRollerCoaster::Component - BEM block `community-lucide_animated_roller_coaster`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-roller-coaster` - The inline root holding the svg
- PART `lucide-animated-roller-coaster-post-1` - Support post 1
- PART `lucide-animated-roller-coaster-post-2` - Support post 2
- PART `lucide-animated-roller-coaster-post-3` - Support post 3
- PART `lucide-animated-roller-coaster-post-4` - Support post 4
- PART `lucide-animated-roller-coaster-post-5` - Support post 5
- PART `lucide-animated-roller-coaster-post-6` - Support post 6
- PART `lucide-animated-roller-coaster-track` - The looping track
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
