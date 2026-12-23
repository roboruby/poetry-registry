# community_lucide_animated_cloud_sun - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_cloud_sun (`lucide_animated_cloud_sun`)

Class: Community::LucideAnimatedCloudSun::Component - BEM block `community-lucide_animated_cloud_sun`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-cloud-sun` - The inline root holding the icon
- PART `lucide-animated-cloud-sun-cloud` - The cloud: shivers diagonally
- PART `lucide-animated-cloud-sun-sun-1` - Sun ray 1: fades in at 0.1s
- PART `lucide-animated-cloud-sun-sun-2` - Sun ray 2: fades in at 0.2s
- PART `lucide-animated-cloud-sun-sun-3` - Sun ray 3: fades in at 0.3s
- PART `lucide-animated-cloud-sun-sun-4` - Sun ray 4: fades in at 0.4s
- PART `lucide-animated-cloud-sun-sun-5` - The sun arc: fades in at 0.5s
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
