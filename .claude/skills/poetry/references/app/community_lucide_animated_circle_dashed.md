# community_lucide_animated_circle_dashed - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_circle_dashed (`lucide_animated_circle_dashed`)

Class: Community::LucideAnimatedCircleDashed::Component - BEM block `community-lucide_animated_circle_dashed`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-circle-dashed` - The inline root holding the svg
- PART `lucide-animated-circle-dashed-dash-1` - Dash 1 of the ring, which fades in 0.1s after the first step
- PART `lucide-animated-circle-dashed-dash-2` - Dash 2 of the ring, which fades in 0.2s after the first step
- PART `lucide-animated-circle-dashed-dash-3` - Dash 3 of the ring, which fades in 0.30000000000000004s after the first step
- PART `lucide-animated-circle-dashed-dash-4` - Dash 4 of the ring, which fades in 0.4s after the first step
- PART `lucide-animated-circle-dashed-dash-5` - Dash 5 of the ring, which fades in 0.5s after the first step
- PART `lucide-animated-circle-dashed-dash-6` - Dash 6 of the ring, which fades in 0.6000000000000001s after the first step
- PART `lucide-animated-circle-dashed-dash-7` - Dash 7 of the ring, which fades in 0.7000000000000001s after the first step
- PART `lucide-animated-circle-dashed-dash-8` - Dash 8 of the ring, which fades in 0.8s after the first step
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
