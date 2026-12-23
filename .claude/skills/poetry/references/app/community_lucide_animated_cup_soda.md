# community_lucide_animated_cup_soda - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_cup_soda (`lucide_animated_cup_soda`)

Class: Community::LucideAnimatedCupSoda::Component - BEM block `community-lucide_animated_cup_soda`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-cup-soda` - The inline root holding the icon
- PART `lucide-animated-cup-soda-wave` - The liquid wave: sways up and down, forever
- PART `lucide-animated-cup-soda-straw` - The straw: bobs and stretches once
- PART `lucide-animated-cup-soda-bubble-1` - A bubble: rises, shrinks and fades, hidden at rest
- PART `lucide-animated-cup-soda-bubble-2` - A bubble: rises, shrinks and fades, hidden at rest
- PART `lucide-animated-cup-soda-bubble-3` - A bubble: rises, shrinks and fades, hidden at rest
- PART `lucide-animated-cup-soda-bubble-4` - A bubble: rises, shrinks and fades, hidden at rest
- PART `lucide-animated-cup-soda-bubble-5` - A bubble: rises, shrinks and fades, hidden at rest
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
