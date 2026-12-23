# community_lucide_animated_layout_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_layout_grid (`lucide_animated_layout_grid`)

Class: Community::LucideAnimatedLayoutGrid::Component - BEM block `community-lucide_animated_layout_grid`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-layout-grid` - The inline root holding the icon
- PART `lucide-animated-layout-grid-top-left` - The top-left square: slides right and back
- PART `lucide-animated-layout-grid-top-right` - The top-right square: slides down and back
- PART `lucide-animated-layout-grid-bottom-right` - The bottom-right square: slides left and back
- PART `lucide-animated-layout-grid-bottom-left` - The bottom-left square: slides up and back
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
