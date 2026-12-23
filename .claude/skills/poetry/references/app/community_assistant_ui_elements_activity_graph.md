# community_assistant_ui_elements_activity_graph - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_activity_graph (`assistant_ui_elements_activity_graph`)

Class: Community::AssistantUiElementsActivityGraph::Component - BEM block `community-assistant_ui_elements_activity_graph`.
- `data:` (any) - default [] - Days of activity: an array of { date:, count: } hashes (string or symbol keys; a Date, Time or YYYY-MM-DD string).
- `end_date:` (any) - The last day shown (the original's end:); today (Date.current) when omitted.
- `start:` (any) - The first day shown; the grid starts on the Monday on or before it. 364 days before end_date: when omitted.
- `title:` (string) - default "" - The heading over the graph.
- `total:` (string) - default "" - The summary beside the heading, in mono (e.g. "1,284 runs").
- PART `assistant-ui-elements-activity-graph` - The paper card: heading, graph and legend
- PART `assistant-ui-elements-activity-graph-header` - The title and total row
- PART `assistant-ui-elements-activity-graph-days` - The weekday labels beside the rows
- PART `assistant-ui-elements-activity-graph-scroller` - The reversed sideways scroller that opens on the newest weeks
- PART `assistant-ui-elements-activity-graph-grid` - The grid of days, one column per week
- PART `assistant-ui-elements-activity-graph-cell` - One day's cell | states: data-level=0|1|2|3|4 (always - the day's level)
- PART `assistant-ui-elements-activity-graph-legend` - The less-to-more scale of levels
- RULE: data: is one { date:, count: } per day; days missing from it count zero, and counts on the same day add up.
- RULE: start: and end_date: are the first and last days shown (the original's end, a Ruby keyword, is end_date:).
- RULE: total: is the text shown beside the title, already formatted by the host.
