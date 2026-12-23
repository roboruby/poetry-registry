# community_lucide_animated_bell_electric - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_bell_electric (`lucide_animated_bell_electric`)

Class: Community::LucideAnimatedBellElectric::Component - BEM block `community-lucide_animated_bell_electric`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-bell-electric` - The inline root holding the svg
- PART `lucide-animated-bell-electric-icon` - The svg itself, which rotates and shakes about its centre
- PART `lucide-animated-bell-electric-arc` - The small arc at the upper right, which shakes on its own
- PART `lucide-animated-bell-electric-dot` - The clapper dot, which shakes, rocks and pulses on its own
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
