# community_lucide_animated_truck - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_truck (`lucide_animated_truck`)

Class: Community::LucideAnimatedTruck::Component - BEM block `community-lucide_animated_truck`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-truck` - The inline root holding the icon
- PART `lucide-animated-truck-speed-1` - Top speed line: hidden at rest, streams backwards while animating
- PART `lucide-animated-truck-speed-2` - Middle speed line: streams backwards, a beat later
- PART `lucide-animated-truck-speed-3` - Bottom speed line: streams backwards, a beat later still
- PART `lucide-animated-truck-body` - The cab and cargo box: bobs
- PART `lucide-animated-truck-wheel-1-carrier` - The rear wheel's wrapper: bobs with the body
- PART `lucide-animated-truck-wheel-1` - The rear wheel: turns about its own centre
- PART `lucide-animated-truck-wheel-2-carrier` - The front wheel's wrapper: bobs with the body
- PART `lucide-animated-truck-wheel-2` - The front wheel: turns about its own centre
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
