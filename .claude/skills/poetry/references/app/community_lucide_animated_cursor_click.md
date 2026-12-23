# community_lucide_animated_cursor_click - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_cursor_click (`lucide_animated_cursor_click`)

Class: Community::LucideAnimatedCursorClick::Component - BEM block `community-lucide_animated_cursor_click`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-cursor-click` - The inline root holding the icon
- PART `lucide-animated-cursor-click-cursor` - The cursor: nudges up, then left, and settles
- PART `lucide-animated-cursor-click-line-top-right` - The top-right click line: hides, then springs back
- PART `lucide-animated-cursor-click-line-left` - The left click line: hides, then springs back
- PART `lucide-animated-cursor-click-line-bottom-left` - The bottom-left click line: hides, then springs back
- PART `lucide-animated-cursor-click-line-top` - The top click line: hides, then springs back
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
