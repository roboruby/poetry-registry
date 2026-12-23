# community_lucide_animated_chart_no_axes_column_decreasing - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_chart_no_axes_column_decreasing (`lucide_animated_chart_no_axes_column_decreasing`)

Class: Community::LucideAnimatedChartNoAxesColumnDecreasing::Component - BEM block `community-lucide_animated_chart_no_axes_column_decreasing`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-chart-no-axes-column-decreasing` - The inline root holding the svg
- PART `lucide-animated-chart-no-axes-column-decreasing-first` - The first bar, which draws out and back in with no delay
- PART `lucide-animated-chart-no-axes-column-decreasing-second` - The second bar, which does the same 0.1s later
- PART `lucide-animated-chart-no-axes-column-decreasing-third` - The third bar, which does the same 0.2s later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
