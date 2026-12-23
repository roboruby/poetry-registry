# community_assistant_ui_elements_chart - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_chart (`assistant_ui_elements_chart`)

Class: Community::AssistantUiElementsChart::Component - BEM block `community-assistant_ui_elements_chart`.
- `delta:` (string) - The change beside the label, as text (e.g. "+12.4%").
- `label:` (string) - The mono caption at the top left.
- `points:` (any) - default [] - The numbers to plot.
- `trend:` (string) - The direction delta moved in; read from delta when omitted.
- `up_is_good:` (boolean) - default true - Whether a rise is good news (revenue) or bad (latency).
- `value:` (string) - The large figure under the caption, already formatted.
- `variant:` (string) - default "area" - area, line or bars.
- `visible_count:` (integer) - default 0 - How many leading points to draw (clamped to 1..points.length).
- PART `assistant-ui-elements-chart` - The paper card
- PART `assistant-ui-elements-chart-header` - The label and delta row
- PART `assistant-ui-elements-chart-label` - The mono label
- PART `assistant-ui-elements-chart-delta` - The change text | states: data-trend=up|down|flat (when delta is given)
- PART `assistant-ui-elements-chart-value` - The large figure
- PART `assistant-ui-elements-chart-svg` - The sparkline
- PART `assistant-ui-elements-chart-baseline` - The faint line along the bottom
- PART `assistant-ui-elements-chart-area` - The tinted area under the line
- PART `assistant-ui-elements-chart-line` - The polyline
- PART `assistant-ui-elements-chart-dot` - The dot on the last shown point
- PART `assistant-ui-elements-chart-bar` - One bar
- RULE: points: is an array of numbers; visible_count: draws the first n of them on a scale that spans all of them.
- RULE: delta: is host-formatted text; trend: overrides the direction read from it; up_is_good: false makes a rise bad news.
