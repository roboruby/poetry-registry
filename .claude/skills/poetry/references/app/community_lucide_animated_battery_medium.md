# community_lucide_animated_battery_medium - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_battery_medium (`lucide_animated_battery_medium`)

Class: Community::LucideAnimatedBatteryMedium::Component - BEM block `community-lucide_animated_battery_medium`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-battery-medium` - The inline root holding the icon
- PART `lucide-animated-battery-medium-line-0` - Charge bar 1: fades out, then back in after a 0.0s delay
- PART `lucide-animated-battery-medium-line-1` - Charge bar 2: fades out, then back in after a 0.4s delay
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
