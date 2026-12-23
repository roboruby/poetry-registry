# community_cult_ui_gateway_route_illustration - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_gateway_route_illustration (`cult_ui_gateway_route_illustration`)

Class: Community::CultUiGatewayRouteIllustration::Component - BEM block `community-cult_ui_gateway_route_illustration`.
- `background_color:` (string) - default "transparent" - The ground behind the drawing.
- `bottom_arc_color:` (string) - default "#CA2A30" - The arc along the bottom.
- `gradient_color:` (string) - default "var(--foreground)" - The gradient ring's colour; its ends fade to a fraction of it.
- `height:` (integer) - default 120 - The SVG's height in pixels.
- `icon_box_fill:` (string) - default "var(--card)" - The fill of the three bubbles.
- `icon_box_stroke:` (string) - default "var(--border)" - The outline of the three bubbles.
- `icon_color:` (string) - default "var(--foreground)" - The default glyphs in the three bubbles.
- `inner_circle_color:` (string) - default "var(--muted-foreground)" - The ring round the centre mark.
- `label:` (string) - default "Gateway route illustration" - The accessible name.
- `left_arc_color:` (string) - default "#FFB224" - The arc on the top left.
- `logo_color:` (string) - default "var(--foreground)" - The centre triangle.
- `show_gradient_ring:` (boolean) - default true - Whether the soft gradient ring under the arcs is drawn.
- `top_arc_color:` (string) - default "#0067D6" - The arc on the top right.
- `width:` (integer) - default 264 - The SVG's width in pixels.
Slots: top_icon (SVG markup replacing the Gemini glyph, drawn in a 32 by 32 box.), left_icon (SVG markup replacing the Anthropic glyph, drawn in a 32 by 32 box.), right_icon (SVG markup replacing the Cohere glyph, drawn in a 32 by 32 box.).
- PART `cult-ui-gateway-route-illustration` - The SVG root
- RULE: width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.
- RULE: Every colour option takes any CSS colour, a theme token such as var(--border) included.
- RULE: The three icon slots take SVG markup drawn in a 32 by 32 box; it is placed inside the bubble.
