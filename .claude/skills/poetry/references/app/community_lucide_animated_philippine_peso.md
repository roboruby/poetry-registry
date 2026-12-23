# community_lucide_animated_philippine_peso - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_philippine_peso (`lucide_animated_philippine_peso`)

Class: Community::LucideAnimatedPhilippinePeso::Component - BEM block `community-lucide_animated_philippine_peso`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-philippine-peso` - The inline root holding the icon
- PART `lucide-animated-philippine-peso-main` - The P: draws in
- PART `lucide-animated-philippine-peso-bar-1` - Upper bar: draws in after a delay
- PART `lucide-animated-philippine-peso-bar-2` - Lower bar: draws in after a delay
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
