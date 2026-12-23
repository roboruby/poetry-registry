# community_lucide_animated_shredder - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_shredder (`lucide_animated_shredder`)

Class: Community::LucideAnimatedShredder::Component - BEM block `community-lucide_animated_shredder`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-shredder` - The inline root holding the icon
- PART `lucide-animated-shredder-paper` - The paper: shakes side to side
- PART `lucide-animated-shredder-strand-1` - A strand: falls and fades in a loop
- PART `lucide-animated-shredder-strand-2` - A strand: falls and fades in a loop
- PART `lucide-animated-shredder-strand-3` - A strand: falls and fades in a loop
- PART `lucide-animated-shredder-strand-4` - A strand: falls and fades in a loop
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
