# community_lucide_animated_alarm_clock - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_alarm_clock (`lucide_animated_alarm_clock`)

Class: Community::LucideAnimatedAlarmClock::Component - BEM block `community-lucide_animated_alarm_clock`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-alarm-clock` - The inline root holding the icon
- PART `lucide-animated-alarm-clock-foot` - A foot: lifts and shakes
- PART `lucide-animated-alarm-clock-face` - The clock face: lifts and shakes
- PART `lucide-animated-alarm-clock-hands` - The hands: lift and shake
- PART `lucide-animated-alarm-clock-bell` - A bell: lifts and shakes further
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
