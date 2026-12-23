# community_lucide_animated_cpu - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_cpu (`lucide_animated_cpu`)

Class: Community::LucideAnimatedCpu::Component - BEM block `community-lucide_animated_cpu`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-cpu` - The inline root holding the icon
- PART `lucide-animated-cpu-pin-top-right` - A pin: stretches vertically and dims, twice
- PART `lucide-animated-cpu-pin-bottom-right` - A pin: stretches vertically and dims, twice
- PART `lucide-animated-cpu-pin-left-lower` - A pin: stretches horizontally and dims, twice
- PART `lucide-animated-cpu-pin-left-upper` - A pin: stretches horizontally and dims, twice
- PART `lucide-animated-cpu-pin-right-lower` - A pin: stretches horizontally and dims, twice
- PART `lucide-animated-cpu-pin-right-upper` - A pin: stretches horizontally and dims, twice
- PART `lucide-animated-cpu-pin-top-left` - A pin: stretches vertically and dims, twice
- PART `lucide-animated-cpu-pin-bottom-left` - A pin: stretches vertically and dims, twice
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
