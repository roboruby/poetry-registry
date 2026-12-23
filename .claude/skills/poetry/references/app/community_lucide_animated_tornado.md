# community_lucide_animated_tornado - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_tornado (`lucide_animated_tornado`)

Class: Community::LucideAnimatedTornado::Component - BEM block `community-lucide_animated_tornado`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-tornado` - The inline root holding the icon
- PART `lucide-animated-tornado-line-1` - Bar 1 from the top: shakes 1 unit to the right and back, twice
- PART `lucide-animated-tornado-line-2` - Bar 2 from the top: shakes 2 units to the right and back, twice
- PART `lucide-animated-tornado-line-3` - Bar 3 from the top: shakes 3 units to the right and back, twice
- PART `lucide-animated-tornado-line-4` - Bar 4 from the top: shakes 4 units to the right and back, twice
- PART `lucide-animated-tornado-line-5` - Bar 5 from the top: shakes 5 units to the right and back, twice
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
