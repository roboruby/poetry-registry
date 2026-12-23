# community_assistant_ui_heat_graph - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_heat_graph (`assistant_ui_heat_graph`)

Class: Community::AssistantUiHeatGraph::Component - BEM block `community-assistant_ui_heat_graph`.
- `data:` (any) - default [] - Days of activity: an array of { date:, count: } hashes (string or symbol keys; a Date, Time or YYYY-MM-DD string).
- `end_date:` (any) - The last day shown; today (Date.current) when omitted.
- PART `assistant-ui-heat-graph` - The root column: the scrolling graph, the legend and the tooltip
- PART `assistant-ui-heat-graph-scroller` - The sideways scroller that keeps the newest weeks in view
- PART `assistant-ui-heat-graph-months` - The month labels over the weeks they start
- PART `assistant-ui-heat-graph-days` - The weekday labels beside the rows
- PART `assistant-ui-heat-graph-grid` - The grid of days, one column per week
- PART `assistant-ui-heat-graph-cell` - One day's square | states: data-level=0|1|2|3|4 (always - the day's level)
- PART `assistant-ui-heat-graph-legend` - The Less-to-More scale of levels
- PART `assistant-ui-heat-graph-tooltip` - The tooltip over the hovered or focused day
- WIRING root: `community--assistant-ui-heat-graph` registers; actions dismiss on keydown@window
- WIRING scroller: `community--assistant-ui-heat-graph` actions reposition on scroll
- WIRING grid: `community--assistant-ui-heat-graph` actions enter on mouseover/focusin, leave on mouseout/focusout, navigate on keydown; targets grid
- WIRING tooltip: `community--assistant-ui-heat-graph` targets tooltip
- WIRING tooltip_count: `community--assistant-ui-heat-graph` targets count
- WIRING tooltip_date: `community--assistant-ui-heat-graph` targets date
- RULE: data: is one { date:, count: } per day; days missing from it count zero, and counts on the same day add up.
- RULE: end_date: is the last day shown (today by default); the graph covers the 52 weeks before it.
