# community_tool_ui_chart - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_chart (`tool_ui_chart`)

Class: Community::ToolUiChart::Component - BEM block `community-tool_ui_chart`.
- `clickable:` (boolean) - default false - Makes bars and hovered points clickable, dispatching community--tool-ui-chart:data-point-click.
- `colors:` (any) - A palette applied to the series in order; any CSS colours. Defaults to var(--chart-1..5).
- `data:` (any) - required - The rows to plot, an array of hashes.
- `description:` (string) - A muted line under the title.
- `id:` (string) - A stable id for the payload, also the chart's DOM id token.
- `series:` (any) - required - The series to plot, an array of { key:, label:, color: } hashes.
- `show_grid:` (boolean) - default true - Draws the horizontal gridlines.
- `show_legend:` (boolean) - default false - Shows the series legend under the chart.
- `title:` (string) - The heading above the chart.
- `type:` (symbol) - one of bar|line, required - The chart kind: bar or line.
- `x_key:` (string) - required - The row key the x axis reads.
- PART `tool-ui-chart` - The root holding the card
- PART `tool-ui-chart-plot` - The chart frame inside the card body | states: data-clickable (present when clickable: bars and points take a pointer cursor)
- WIRING root: `community--tool-ui-chart` (if clickable) registers; values rows, x_key, labels; actions pick on click
- RULE: data: is an array of rows; every row carries x_key: (a string or number) and a number or nil for each series key.
- RULE: series: is an array of { key:, label:, color: }; color: wins over colors:, which is applied in order and defaults to the theme's chart ramp.
- RULE: clickable: true dispatches community--tool-ui-chart:data-point-click with seriesKey, seriesLabel, xValue, yValue, index and payload.
