# community_cult_ui_analytics_chart - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_analytics_chart (`cult_ui_analytics_chart`)

Class: Community::CultUiAnalyticsChart::Component - BEM block `community-cult_ui_analytics_chart`.
- `data:` (any) - default [{"date" => "2023-09-10", "label" => "buy-it-now", "value" => 8420}, {"date" => "2023-10-15", "label" => "buy-it-now", "value" => 12891}, {"date" => "2023-12-10", "label" => "buy-it-now", "value" => 21291}, {"date" => "2024-01-20", "label" => "buy-it-now", "value" => 28530}, {"date" => "2024-02-15", "label" => "buy-it-now", "value" => 30102}, {"date" => "2024-03-10", "label" => "buy-it-now", "value" => 33847}, {"date" => "2024-04-10", "label" => "buy-it-now", "value" => 40171}] - The points, oldest first: an array of { date:, label:, value: } hashes.
- `dot_colors:` (any) - Colours for the dots and cards by index; a point without one takes the palette's colour for its place.
- `gradient_stops:` (any) - default [{"offset" => "0%", "color" => "#FF975C"}, {"offset" => "33%", "color" => "#E9EB4E"}, {"offset" => "66%", "color" => "#9AE13E"}, {"offset" => "100%", "color" => "#35C442"}] - The line's colours: an array of { offset:, color: } hashes, offset a percentage across the line.
- `grid_lines:` (integer) - default 5 - The number of grid lines, from the top of the plot to its bottom.
- `height:` (integer) - default 280 - The drawing's height in view box units, beside its width of 600.
- `pinned_indices:` (any) - The indices of the points whose cards show from the start; the third and the last when omitted.
- `value_label:` (string) - default "clicks" - The unit written after each value in the cards.
- PART `cult-ui-analytics-chart` - The chart's box, as wide as its container up to 600px, named for assistive technology
- PART `cult-ui-analytics-chart-svg` - The drawing: grid lines, the line and the dots, scaled to the box's width
- PART `cult-ui-analytics-chart-grid-line` - One grid line, in the border colour
- PART `cult-ui-analytics-chart-line` - The line through the points, stroked with the gradient
- PART `cult-ui-analytics-chart-dot` - One point's dot | states: data-active (the point's card shows; the dot gives way to the card's ring)
- PART `cult-ui-analytics-chart-points` - The layer of cards over the drawing, one keyboard stop moved by the arrow keys
- PART `cult-ui-analytics-chart-point` - One point's ring and card, centred on the point and named with its date and value | states: data-pinned (the card shows from the start); data-active (the card shows: pinned, pointed at or focused); data-raised (pointed at or focused: the card lies over the pinned ones)
- PART `cult-ui-analytics-chart-card` - The card: the date over the label chip and the value | states: data-side=top|bottom (always - where the card sits from its point)
- PART `cult-ui-analytics-chart-date` - The card's date, as Sun, Dec 10, 2023
- PART `cult-ui-analytics-chart-chip` - The point's label on a tint of its colour
- PART `cult-ui-analytics-chart-amount` - The value with thousands separators, and the unit
- WIRING root: `community--cult-ui-analytics-chart` registers; actions move on mousemove, leave on mouseleave, dismiss on keydown@window
- WIRING svg: `community--cult-ui-analytics-chart` targets svg
- WIRING dot: `community--cult-ui-analytics-chart` targets dot
- WIRING points: `poetry--core--roving-focus` registers; values orientation, loop; actions keydown on keydown | `community--cult-ui-analytics-chart` actions focusPoint on focusin, blurPoint on focusout
- WIRING point: `community--cult-ui-analytics-chart` targets point
- BEHAVIOR roving_focus (on points) - Arrow, Home and End keys move focus across the group's items.
- RULE: data: is one { date:, label:, value: } per point, oldest first; date: is a Date or YYYY-MM-DD, value: a number.
- RULE: pinned_indices: are the points whose cards show from the start: the third and the last by default (both of two, the one of one).
- RULE: The line's gradient and the dots' palette are the item's own colours; pass gradient_stops: and dot_colors: (any CSS colour, var(--chart-1) included) to wear the theme's.
