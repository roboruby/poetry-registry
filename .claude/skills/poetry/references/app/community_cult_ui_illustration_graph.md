# community_cult_ui_illustration_graph - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_illustration_graph (`cult_ui_illustration_graph`)

Class: Community::CultUiIllustrationGraph::Component - BEM block `community-cult_ui_illustration_graph`.
- `background_color:` (string) - default "transparent" - The ground behind the drawing.
- `badge_text:` (string) - default "5xx" - The words in the badge.
- `card_fill:` (string) - default "var(--card)" - The fill of the chart and footer cards.
- `card_stroke:` (string) - default "var(--border)" - The outline of both cards.
- `data_points:` (any) - default [{"x" => 40, "y" => 107}, {"x" => 102, "y" => 107}, {"x" => 119.5, "y" => 105.5}, {"x" => 147.5, "y" => 107}, {"x" => 174.5, "y" => 107}, {"x" => 216.5, "y" => 107}, {"x" => 224, "y" => 99.5}, {"x" => 228.5, "y" => 102.5}, {"x" => 237, "y" => 90}, {"x" => 257, "y" => 84}, {"x" => 280.5, "y" => 50.5}, {"x" => 293.5, "y" => 55}, {"x" => 313.5, "y" => 53.5}, {"x" => 336.5, "y" => 74}, {"x" => 352.5, "y" => 99.5}, {"x" => 367, "y" => 107}, {"x" => 417.5, "y" => 107}] - The line's points, { x:, y: } in the 450 by 185 drawing.
- `error_badge_color:` (string) - default "var(--destructive)" - The badge's outline.
- `error_badge_text_color:` (string) - default "var(--destructive)" - The badge's text.
- `error_line_color:` (string) - default "var(--destructive)" - The data line inside the error region.
- `error_region:` (any) - default {"start" => 205, "end" => 355} - { start:, end: } in x: the stretch drawn red over the band.
- `footer_text:` (string) - default "Investigate 12h ago / now" - The words in the footer card.
- `grid_line_color:` (string) - default "var(--border)" - The three grid lines.
- `header_text:` (string) - default "api / api/error rate / error rate" - The words beside the badge.
- `height:` (integer) - default 185 - The SVG's height in pixels.
- `highlight_area_color:` (string) - default "color-mix(in srgb, var(--destructive) 8%, transparent)" - The band behind the error region, drawn at half opacity.
- `highlight_border_color:` (string) - default "color-mix(in srgb, var(--destructive) 25%, transparent)" - The dotted edges of that band.
- `label:` (string) - default "API error rate graph" - The accessible name.
- `muted_text_color:` (string) - default "var(--muted-foreground)" - The header, axis labels and footer text.
- `primary_line_color:` (string) - default "#0070F3" - The data line outside the error region.
- `show_highlight_area:` (boolean) - default true - Whether the band, its edges and the red stretch are drawn.
- `text_color:` (string) - default "var(--card-foreground)" - The colour the badge icon draws in (currentColor).
- `width:` (integer) - default 450 - The SVG's width in pixels.
- `x_axis_labels:` (any) - default ["12h ago", "now"] - The time axis's start and end labels.
- `y_axis_labels:` (any) - default ["40%", "20%", "0%"] - The three grid lines' labels, top to bottom.
Slots: badge_icon (SVG markup drawn in the badge from (19, 18), in text_color as currentColor.).
- PART `cult-ui-illustration-graph` - The SVG root
- RULE: width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.
- RULE: class: "h-auto" lets it shrink in proportion when its container is narrower than width:.
- RULE: Every colour option takes any CSS colour, a theme token such as var(--card) included.
- RULE: data_points: are { x:, y: } in the 450 by 185 drawing: the chart's grid runs from x 39 to 419, y 107 is its 0% line and y 51 its top line.
- RULE: Every word the illustration draws is an option: badge_text, header_text, footer_text, y_axis_labels (three, top to bottom) and x_axis_labels (its start and end).
