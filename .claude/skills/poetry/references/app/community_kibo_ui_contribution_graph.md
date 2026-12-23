# community_kibo_ui_contribution_graph - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_contribution_graph (`kibo_ui_contribution_graph`)

Class: Community::KiboUiContributionGraph::Component - BEM block `community-kibo_ui_contribution_graph`.
- `block_margin:` (integer) - default 4 - The gap between squares, in pixels.
- `block_radius:` (integer) - default 2 - A square's corner radius, in pixels.
- `block_size:` (integer) - default 12 - A square's side, in pixels.
- `data:` (any) - default [] - Days of activity: an array of { date:, count:, level: } hashes.
- `font_size:` (integer) - default 14 - The labels' font size, in pixels.
- `hide_footer:` (boolean) - default false - Leaves the total and the legend out.
- `hide_month_labels:` (boolean) - default false - Leaves the month labels out.
- `max_level:` (integer) - default 4 - The highest level; levels shade from 0 (none) to this.
- `total_count:` (integer) - The total shown in the footer; the sum of the counts when omitted.
- `week_start:` (integer) - default 0 - The first day of each column: 0 is Sunday, 1 Monday.
- PART `kibo-ui-contribution-graph` - The root column: the calendar over the footer
- PART `kibo-ui-contribution-graph-calendar` - The scrolling frame around the SVG grid
- PART `kibo-ui-contribution-graph-block` - One day's square | states: data-level=0|1|2|3|4 (always - the day's level)
- PART `kibo-ui-contribution-graph-footer` - The row holding the total and the legend
- PART `kibo-ui-contribution-graph-total` - The total activity for the year
- PART `kibo-ui-contribution-graph-legend` - The less-to-more scale of shades
- RULE: data: is one { date:, count:, level: } per day with activity; level runs 0 to max_level: and sets the shade.
- RULE: The graph names itself and each square for screen readers; say in the surrounding text what the activity is.
