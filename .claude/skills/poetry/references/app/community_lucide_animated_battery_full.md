# community_lucide_animated_battery_full - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_battery_full (`lucide_animated_battery_full`)

Class: Community::LucideAnimatedBatteryFull::Component - BEM block `community-lucide_animated_battery_full`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-battery-full` - The inline root holding the icon
- PART `lucide-animated-battery-full-line-0` - Charge bar 1: fades out, then back in after a 0.0s delay
- PART `lucide-animated-battery-full-line-1` - Charge bar 2: fades out, then back in after a 0.4s delay
- PART `lucide-animated-battery-full-line-2` - Charge bar 3: fades out, then back in after a 0.8s delay
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
