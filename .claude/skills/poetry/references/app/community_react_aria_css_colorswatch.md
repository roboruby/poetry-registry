# community_react_aria_css_colorswatch - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_colorswatch (`react_aria_css_colorswatch`)

Class: Community::ReactAriaCssColorswatch::Component - BEM block `community-react_aria_css_colorswatch`.
- `color:` (string) - default "transparent" - Any CSS colour; it is the swatch's data, not a theme default.
- `label:` (string) - The accessible name; the colour in words when omitted ("cyan blue").
- PART `react-aria-css-colorswatch` - The round swatch, role img
- RULE: color: is any CSS colour (hex, rgb(), hsl(), oklch(), a name); alpha shows the checkerboard through it.
- RULE: label: names the colour for screen readers; without it a hex, rgb(), hsl() or hsb() colour is named in words ("cyan blue").
