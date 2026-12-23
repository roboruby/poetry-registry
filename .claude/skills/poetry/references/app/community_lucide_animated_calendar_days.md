# community_lucide_animated_calendar_days - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_calendar_days (`lucide_animated_calendar_days`)

Class: Community::LucideAnimatedCalendarDays::Component - BEM block `community-lucide_animated_calendar_days`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-calendar-days` - The inline root holding the icon
- PART `lucide-animated-calendar-days-day-1` - Day dot 1: dims to 0.3 and back after 0s
- PART `lucide-animated-calendar-days-day-2` - Day dot 2: dims to 0.3 and back after 0.1s
- PART `lucide-animated-calendar-days-day-3` - Day dot 3: dims to 0.3 and back after 0.2s
- PART `lucide-animated-calendar-days-day-4` - Day dot 4: dims to 0.3 and back after 0.3s
- PART `lucide-animated-calendar-days-day-5` - Day dot 5: dims to 0.3 and back after 0.4s
- PART `lucide-animated-calendar-days-day-6` - Day dot 6: dims to 0.3 and back after 0.5s
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
