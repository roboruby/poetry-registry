# community_lucide_animated_grip_horizontal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_grip_horizontal (`lucide_animated_grip_horizontal`)

Class: Community::LucideAnimatedGripHorizontal::Component - BEM block `community-lucide_animated_grip_horizontal`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-grip-horizontal` - The inline root holding the svg
- PART `lucide-animated-grip-horizontal-dot-1` - Dot 1 in source order, delayed 0s
- PART `lucide-animated-grip-horizontal-dot-2` - Dot 2 in source order, delayed 0.15s
- PART `lucide-animated-grip-horizontal-dot-3` - Dot 3 in source order, delayed 0.3s
- PART `lucide-animated-grip-horizontal-dot-4` - Dot 4 in source order, delayed 0.25s
- PART `lucide-animated-grip-horizontal-dot-5` - Dot 5 in source order, delayed 0.4s
- PART `lucide-animated-grip-horizontal-dot-6` - Dot 6 in source order, delayed 0.55s
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
