# community_cult_ui_gateway_svg_illustration - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_gateway_svg_illustration (`cult_ui_gateway_svg_illustration`)

Class: Community::CultUiGatewaySvgIllustration::Component - BEM block `community-cult_ui_gateway_svg_illustration`.
- `background_color:` (string) - default "transparent" - The ground behind the drawing; the bottom line fades into it.
- `border_color:` (string) - default "var(--border)" - The grid squares, which fade outward.
- `center_line_color:` (string) - default "#FFB224" - The line from the centre box.
- `circle_stroke_color:` (string) - default "var(--muted-foreground)" - The outline of the bottom circle and the top of the line below it.
- `height:` (integer) - default 120 - The SVG's height in pixels.
- `icon_box_fill:` (string) - default "var(--card)" - The fill of the three boxes.
- `icon_box_stroke:` (string) - default "var(--border)" - The outline of the three boxes.
- `icon_color:` (string) - default "var(--foreground)" - The default glyphs in the three boxes.
- `label:` (string) - default "Gateway svg illustration" - The accessible name.
- `left_line_color:` (string) - default "#0067D6" - The line from the left box.
- `logo_color:` (string) - default "var(--foreground)" - The triangle in the bottom circle.
- `right_line_color:` (string) - default "#CA2A30" - The line from the right box.
- `show_background_grid:` (boolean) - default true - Whether the grid of rounded squares is drawn.
- `width:` (integer) - default 264 - The SVG's width in pixels.
Slots: left_icon (SVG markup replacing the gear, drawn in a 32 by 32 box.), center_icon (SVG markup replacing the gauge, drawn in a 32 by 32 box.), right_icon (SVG markup replacing the gear, drawn in a 32 by 32 box.).
- PART `cult-ui-gateway-svg-illustration` - The SVG root
- RULE: width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.
- RULE: Every colour option takes any CSS colour, a theme token such as var(--border) included.
- RULE: The three icon slots take SVG markup drawn in a 32 by 32 box; it is placed inside the node box.
