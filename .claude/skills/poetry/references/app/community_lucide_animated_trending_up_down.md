# community_lucide_animated_trending_up_down - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_trending_up_down (`lucide_animated_trending_up_down`)

Class: Community::LucideAnimatedTrendingUpDown::Component - BEM block `community-lucide_animated_trending_up_down`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-trending-up-down` - The inline root holding the icon
- PART `lucide-animated-trending-up-down-svg` - The whole icon: nudges and settles
- PART `lucide-animated-trending-up-down-down-line` - The falling line: draws on
- PART `lucide-animated-trending-up-down-down-head` - The falling arrowhead: draws on after its line
- PART `lucide-animated-trending-up-down-up-line` - The rising line: draws on
- PART `lucide-animated-trending-up-down-up-head` - The rising arrowhead: draws on after its line
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
