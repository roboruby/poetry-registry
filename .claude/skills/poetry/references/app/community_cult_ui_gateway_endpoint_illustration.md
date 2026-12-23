# community_cult_ui_gateway_endpoint_illustration - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_gateway_endpoint_illustration (`cult_ui_gateway_endpoint_illustration`)

Class: Community::CultUiGatewayEndpointIllustration::Component - BEM block `community-cult_ui_gateway_endpoint_illustration`.
- `background_color:` (string) - default "transparent" - The ground behind the drawing; the rings and input line fade into it.
- `bottom_left_line_color:` (string) - default "#067A6F" - The line to the bottom left bubble.
- `bottom_right_line_color:` (string) - default "#FFB224" - The line to the bottom right bubble.
- `center_circle_stroke:` (string) - default "var(--muted-foreground)" - The ring round the centre mark.
- `circle_stroke_color:` (string) - default "var(--border)" - The three outer rings.
- `height:` (integer) - default 120 - The SVG's height in pixels.
- `icon_box_fill:` (string) - default "var(--card)" - The fill of the four bubbles.
- `icon_box_stroke:` (string) - default "var(--border)" - The outline of the four bubbles.
- `icon_color:` (string) - default "var(--foreground)" - The default glyphs in the four bubbles.
- `input_line_color:` (string) - default "var(--muted-foreground)" - The line coming in from the left.
- `label:` (string) - default "Gateway endpoint illustration" - The accessible name.
- `logo_color:` (string) - default "var(--foreground)" - The centre triangle.
- `show_radial_circles:` (boolean) - default true - Whether the three outer rings are drawn.
- `top_left_line_color:` (string) - default "#0067D6" - The line to the top left bubble.
- `top_right_line_color:` (string) - default "#CA2A30" - The line to the top right bubble.
- `width:` (integer) - default 264 - The SVG's width in pixels.
Slots: top_left_icon (SVG markup replacing the OpenAI glyph, drawn in a 32 by 32 box.), top_right_icon (SVG markup replacing the Anthropic glyph, drawn in a 32 by 32 box.), bottom_left_icon (SVG markup replacing the three dots, drawn in a 32 by 32 box.), bottom_right_icon (SVG markup replacing the xAI glyph, drawn in a 32 by 32 box.).
- PART `cult-ui-gateway-endpoint-illustration` - The SVG root
- RULE: width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.
- RULE: Every colour option takes any CSS colour, a theme token such as var(--border) included.
- RULE: The four icon slots take SVG markup drawn in a 32 by 32 box; it is placed inside the bubble.
