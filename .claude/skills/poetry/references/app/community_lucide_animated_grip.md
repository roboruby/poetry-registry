# community_lucide_animated_grip - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_grip (`lucide_animated_grip`)

Class: Community::LucideAnimatedGrip::Component - BEM block `community-lucide_animated_grip`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-grip` - The inline root holding the svg
- PART `lucide-animated-grip-dot-1` - Dot 1 in source order, delayed 0s
- PART `lucide-animated-grip-dot-2` - Dot 2 in source order, delayed 0.07s
- PART `lucide-animated-grip-dot-3` - Dot 3 in source order, delayed 0.14s
- PART `lucide-animated-grip-dot-4` - Dot 4 in source order, delayed 0.21s
- PART `lucide-animated-grip-dot-5` - Dot 5 in source order, delayed 0.28s
- PART `lucide-animated-grip-dot-6` - Dot 6 in source order, delayed 0.35s
- PART `lucide-animated-grip-dot-7` - Dot 7 in source order, delayed 0.42s
- PART `lucide-animated-grip-dot-8` - Dot 8 in source order, delayed 0.49s
- PART `lucide-animated-grip-dot-9` - Dot 9 in source order, delayed 0.56s
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
