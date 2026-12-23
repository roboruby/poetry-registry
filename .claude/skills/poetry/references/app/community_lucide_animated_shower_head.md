# community_lucide_animated_shower_head - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_shower_head (`lucide_animated_shower_head`)

Class: Community::LucideAnimatedShowerHead::Component - BEM block `community-lucide_animated_shower_head`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-shower-head` - The inline root holding the svg
- PART `lucide-animated-shower-head-drop-1` - An animated part
- PART `lucide-animated-shower-head-drop-2` - An animated part
- PART `lucide-animated-shower-head-drop-3` - An animated part
- PART `lucide-animated-shower-head-drop-4` - An animated part
- PART `lucide-animated-shower-head-drop-5` - An animated part
- PART `lucide-animated-shower-head-drop-6` - An animated part
- PART `lucide-animated-shower-head-drop-7` - An animated part
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
