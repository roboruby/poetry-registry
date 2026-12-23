# community_lucide_animated_wifi - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_wifi (`lucide_animated_wifi`)

Class: Community::LucideAnimatedWifi::Component - BEM block `community-lucide_animated_wifi`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-wifi` - The inline root holding the icon
- PART `lucide-animated-wifi-level-1` - The dot: its fade-out targets its own value, so it never moves
- PART `lucide-animated-wifi-level-2` - The nearest arc: fades out, then springs back in
- PART `lucide-animated-wifi-level-3` - The middle arc: fades out, then springs back in a beat later
- PART `lucide-animated-wifi-level-4` - The outer arc: fades out, then springs back in last
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
