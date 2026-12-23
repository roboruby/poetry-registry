# community_cult_ui_illustration_fluid_rendering - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_illustration_fluid_rendering (`cult_ui_illustration_fluid_rendering`)

Class: Community::CultUiIllustrationFluidRendering::Component - BEM block `community-cult_ui_illustration_fluid_rendering`.
- `browser_dot_color:` (string) - default "color-mix(in oklab, var(--foreground) 12%, transparent)" - The three dots on the browser card.
- `card_fill:` (string) - default "var(--card)" - The fill of the browser and destination cards, and of the picture's shapes.
- `card_stroke:` (string) - default "var(--border)" - The outline of the cards.
- `connector_fill:` (string) - default "var(--card)" - The fill of the dots where the lines meet the cards.
- `connector_line_color:` (string) - default "color-mix(in oklab, var(--muted-foreground) 60%, transparent)" - The line from the browser to the centre card.
- `connector_stroke:` (string) - default "var(--border)" - The outline of those dots.
- `dashed_stroke:` (string) - default "color-mix(in oklab, var(--muted-foreground) 35%, transparent)" - The dashed outlines in the browser.
- `height:` (integer) - default 195 - The SVG's height in pixels.
- `image_placeholder_fill:` (string) - default "var(--muted)" - The fill of the picture placeholders.
- `label:` (string) - default "Fluid rendering flow illustration" - The accessible name.
- `labels:` (any) - default ["Shopify", "BigCommerce", "Contentful", "Vercel Store"] - The four destination names, top to bottom.
- `line_color_blue:` (string) - default "#52AEFF" - The line to the top card.
- `line_color_orange:` (string) - default "#FFB224" - The line to the third card.
- `line_color_red:` (string) - default "#E5484D" - The line to the second card.
- `line_color_teal:` (string) - default "#45DEC4" - The line to the bottom card.
- `logo_color:` (string) - default "var(--card-foreground)" - The centre triangle and the BigCommerce logo.
- `muted_text_color:` (string) - default "var(--muted-foreground)" - The destination names and the store logo.
- `placeholder_fill:` (string) - default "var(--card)" - The fill of the browser's placeholder bars.
- `placeholder_stroke:` (string) - default "var(--border)" - The outline of the placeholder shapes.
- `text_color:` (string) - default "var(--foreground)" - Colour the four icon slots draw in (currentColor).
- `width:` (integer) - default 448 - The SVG's width in pixels.
Slots: top_icon (SVG markup replacing the Shopify logo, drawn from (318, 7).), upper_mid_icon (SVG markup replacing the BigCommerce logo, drawn from (321, 62).), lower_mid_icon (SVG markup replacing the Contentful logo, drawn from (321, 117).), bottom_icon (SVG markup replacing the store logo, drawn from (321, 167).).
- PART `cult-ui-illustration-fluid-rendering` - The SVG root
- RULE: width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.
- RULE: class: "h-auto" lets it shrink in proportion when its container is narrower than width:.
- RULE: Every colour option takes any CSS colour, a theme token such as var(--card) included.
- RULE: labels: are the four destination names, top to bottom.
- RULE: top_icon, upper_mid_icon, lower_mid_icon and bottom_icon slots take SVG markup drawn in the card's own coordinates, from (318, 7), (321, 62), (321, 117) and (321, 167), replacing the default logo.
