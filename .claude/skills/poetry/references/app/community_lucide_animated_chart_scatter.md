# community_lucide_animated_chart_scatter - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_chart_scatter (`lucide_animated_chart_scatter`)

Class: Community::LucideAnimatedChartScatter::Component - BEM block `community-lucide_animated_chart_scatter`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-chart-scatter` - The inline root holding the icon
- PART `lucide-animated-chart-scatter-dot-1` - Dot 1: fades out, then back in after 0s
- PART `lucide-animated-chart-scatter-dot-2` - Dot 2: fades out, then back in after 0.15s
- PART `lucide-animated-chart-scatter-dot-3` - Dot 3: fades out, then back in after 0.3s
- PART `lucide-animated-chart-scatter-dot-4` - Dot 4: fades out, then back in after 0.45s
- PART `lucide-animated-chart-scatter-dot-5` - Dot 5: fades out, then back in after 0.6s
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
