# community_lucide_animated_chart_bar_increasing - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_chart_bar_increasing (`lucide_animated_chart_bar_increasing`)

Class: Community::LucideAnimatedChartBarIncreasing::Component - BEM block `community-lucide_animated_chart_bar_increasing`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-chart-bar-increasing` - The inline root holding the svg
- PART `lucide-animated-chart-bar-increasing-first` - The first bar, which draws out and back in with no delay
- PART `lucide-animated-chart-bar-increasing-second` - The second bar, which does the same 0.1s later
- PART `lucide-animated-chart-bar-increasing-third` - The third bar, which does the same 0.2s later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
