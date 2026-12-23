# community_lucide_animated_brain - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_brain (`lucide_animated_brain`)

Class: Community::LucideAnimatedBrain::Component - BEM block `community-lucide_animated_brain`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-brain` - The inline root holding the icon
- PART `lucide-animated-brain-icon` - The svg: swells and thickens, forever
- PART `lucide-animated-brain-stem` - The stem: shortens and slides
- PART `lucide-animated-brain-side` - The inner chevron: shortens and slides
- PART `lucide-animated-brain-top-arc` - A top arc: shortens a little
- PART `lucide-animated-brain-lower-arc` - A lower arc: shortens a little
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
