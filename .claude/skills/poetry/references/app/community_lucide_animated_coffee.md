# community_lucide_animated_coffee - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_coffee (`lucide_animated_coffee`)

Class: Community::LucideAnimatedCoffee::Component - BEM block `community-lucide_animated_coffee`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-coffee` - The inline root holding the svg
- PART `lucide-animated-coffee-steam-1` - A wisp of steam, which rises 3 units while fading in and out in a loop
- PART `lucide-animated-coffee-steam-2` - A wisp of steam, which rises 3 units while fading in and out in a loop
- PART `lucide-animated-coffee-steam-3` - A wisp of steam, which rises 3 units while fading in and out in a loop
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
