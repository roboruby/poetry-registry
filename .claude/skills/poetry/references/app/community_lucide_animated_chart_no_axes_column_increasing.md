# community_lucide_animated_chart_no_axes_column_increasing - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_chart_no_axes_column_increasing (`lucide_animated_chart_no_axes_column_increasing`)

Class: Community::LucideAnimatedChartNoAxesColumnIncreasing::Component - BEM block `community-lucide_animated_chart_no_axes_column_increasing`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-chart-no-axes-column-increasing` - The inline root holding the icon
- PART `lucide-animated-chart-no-axes-column-increasing-bar-1` - Bar 1: erases and redraws after a 0s delay
- PART `lucide-animated-chart-no-axes-column-increasing-bar-2` - Bar 2: erases and redraws after a 0.1s delay
- PART `lucide-animated-chart-no-axes-column-increasing-bar-3` - Bar 3: erases and redraws after a 0.2s delay
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
