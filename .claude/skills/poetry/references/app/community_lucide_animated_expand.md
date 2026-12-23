# community_lucide_animated_expand - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_expand (`lucide_animated_expand`)

Class: Community::LucideAnimatedExpand::Component - BEM block `community-lucide_animated_expand`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-expand` - The inline root holding the icon
- PART `lucide-animated-expand-corner-bottom-right` - The bottom right corner: moves out
- PART `lucide-animated-expand-corner-bottom-left` - The bottom left corner: moves out
- PART `lucide-animated-expand-corner-top-right` - The top right corner: moves out
- PART `lucide-animated-expand-corner-top-left` - The top left corner: moves out
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
