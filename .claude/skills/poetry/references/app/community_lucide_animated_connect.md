# community_lucide_animated_connect - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_connect (`lucide_animated_connect`)

Class: Community::LucideAnimatedConnect::Component - BEM block `community-lucide_animated_connect`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-connect` - The inline root holding the icon
- PART `lucide-animated-connect-end-top` - The top-right spark end: its path stretches
- PART `lucide-animated-connect-end-bottom` - The bottom-left spark end: its path stretches
- PART `lucide-animated-connect-socket` - The socket: slides toward the plug
- PART `lucide-animated-connect-prong-near` - The near prong: shrinks toward the join
- PART `lucide-animated-connect-prong-far` - The far prong: shrinks toward the join
- PART `lucide-animated-connect-plug` - The plug: slides toward the socket
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
