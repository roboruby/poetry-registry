# community_lucide_animated_syringe - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_syringe (`lucide_animated_syringe`)

Class: Community::LucideAnimatedSyringe::Component - BEM block `community-lucide_animated_syringe`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 5.632 - The stroke width in the 512-unit viewBox (5.632, what the original draws).
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-syringe` - The inline root holding the icon
- PART `lucide-animated-syringe-body` - The whole svg: slides down-left and tilts, held
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
