# community_lucide_animated_chart_line - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_chart_line (`lucide_animated_chart_line`)

Class: Community::LucideAnimatedChartLine::Component - BEM block `community-lucide_animated_chart_line`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-chart-line` - The inline root holding the svg
- PART `lucide-animated-chart-line-line` - The trend line, which draws in after a short delay while fading up
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
