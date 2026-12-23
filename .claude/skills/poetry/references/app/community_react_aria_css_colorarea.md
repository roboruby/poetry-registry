# community_react_aria_css_colorarea - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_colorarea (`react_aria_css_colorarea`)

Class: Community::ReactAriaCssColorarea::Component - BEM block `community-react_aria_css_colorarea`.
- `color_space:` (symbol) - one of hsb|hsl|rgb, default "hsb" - hsb, hsl or rgb: the space the axes' channels belong to.
- `disabled:` (boolean) - default false - Greys the area out and ignores the pointer and keys.
- `value:` (string) - required - The colour: #rgb, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb(), alpha optional.
- `x_channel:` (symbol) - The channel across: hue, saturation, brightness or lightness, or red, green or blue in rgb.
- `x_name:` (string) - The form name the x channel is submitted under.
- `y_channel:` (symbol) - The channel up, from the same space as x_channel:.
- `y_name:` (string) - The form name the y channel is submitted under.
- PART `react-aria-css-colorarea` - The square the colour is painted on | states: data-space=hsb|hsl|rgb (always); data-x-channel (always - the channel across); data-y-channel (always - the channel up)
- WIRING root: `community--react-aria-css-colorarea` registers; values space, hue, x, y, x_channel, y_channel, z, alpha; actions press on pointerdown, drag on pointermove, release on pointerup/pointercancel
- WIRING thumb: `community--react-aria-css-colorarea` targets thumb
- WIRING x_input: `community--react-aria-css-colorarea` actions key on keydown, input on input; targets xInput
- WIRING y_input: `community--react-aria-css-colorarea` actions key on keydown, input on input; targets yInput
- RULE: value: is the colour, as #rgb, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb() (with or without alpha); there is no default colour.
- RULE: x_channel: and y_channel: name two channels of color_space: (hsb, hsl or rgb); by default saturation by brightness or lightness, red by green.
- RULE: Listen for community--react-aria-css-colorarea:change and :change-end; detail carries x, y, each channel by name, alpha, value (in the area's space) and hex.
