# community_lucide_animated_waypoints - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_waypoints (`lucide_animated_waypoints`)

Class: Community::LucideAnimatedWaypoints::Component - BEM block `community-lucide_animated_waypoints`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-waypoints` - The inline root holding the icon
- PART `lucide-animated-waypoints-circle-top` - The top stop
- PART `lucide-animated-waypoints-path-1` - The first link
- PART `lucide-animated-waypoints-circle-left` - The left stop
- PART `lucide-animated-waypoints-path-2` - The middle link
- PART `lucide-animated-waypoints-circle-right` - The right stop
- PART `lucide-animated-waypoints-path-3` - The last link
- PART `lucide-animated-waypoints-circle-bottom` - The bottom stop
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
