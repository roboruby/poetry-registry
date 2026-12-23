# community_lucide_animated_chevrons_left_right - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_chevrons_left_right (`lucide_animated_chevrons_left_right`)

Class: Community::LucideAnimatedChevronsLeftRight::Component - BEM block `community-lucide_animated_chevrons_left_right`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-chevrons-left-right` - The inline root holding the icon
- PART `lucide-animated-chevrons-left-right-first` - The first chevron: holds at -2px on x
- PART `lucide-animated-chevrons-left-right-second` - The second chevron: holds at 2px on x
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
