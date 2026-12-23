# community_lucide_animated_angry - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_angry (`lucide_animated_angry`)

Class: Community::LucideAnimatedAngry::Component - BEM block `community-lucide_animated_angry`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-angry` - The inline root holding the icon
- PART `lucide-animated-angry-mouth` - The mouth: lifts 0.5px and back
- PART `lucide-animated-angry-left-eyebrow` - The left brow: tilts 20deg and back
- PART `lucide-animated-angry-right-eyebrow` - The right brow: tilts -20deg and back
- PART `lucide-animated-angry-eye` - An eye: swells and back
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
