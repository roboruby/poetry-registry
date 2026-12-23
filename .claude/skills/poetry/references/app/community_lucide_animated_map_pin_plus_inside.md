# community_lucide_animated_map_pin_plus_inside - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_map_pin_plus_inside (`lucide_animated_map_pin_plus_inside`)

Class: Community::LucideAnimatedMapPinPlusInside::Component - BEM block `community-lucide_animated_map_pin_plus_inside`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-map-pin-plus-inside` - The inline root holding the icon
- PART `lucide-animated-map-pin-plus-inside-svg` - The whole icon: lifts and settles
- PART `lucide-animated-map-pin-plus-inside-vertical` - The vertical stroke of the plus: draws second
- PART `lucide-animated-map-pin-plus-inside-horizontal` - The horizontal stroke of the plus: draws first
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
