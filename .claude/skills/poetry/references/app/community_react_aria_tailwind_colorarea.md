# community_react_aria_tailwind_colorarea - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_colorarea (`react_aria_tailwind_colorarea`)

Class: Community::ReactAriaTailwindColorarea::Component - BEM block `community-react_aria_tailwind_colorarea`.
- `color_space:` (symbol) - one of hsb|hsl|rgb, default "hsb" - hsb, hsl or rgb: the space the axes' channels belong to.
- `disabled:` (boolean) - default false - Greys the area out and ignores the pointer and keys.
- `value:` (string) - required - The colour: #rgb, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb(), alpha optional.
- `x_channel:` (symbol) - The channel across: hue, saturation, brightness or lightness, or red, green or blue in rgb.
- `x_name:` (string) - The form name the x channel is submitted under.
- `y_channel:` (symbol) - The channel up, from the same space as x_channel:.
- `y_name:` (string) - The form name the y channel is submitted under.
- PART `react-aria-tailwind-colorarea` - The square the colour is painted on
- WIRING root: `community--react-aria-css-colorarea` registers; values space, hue, x, y, x_channel, y_channel, z, alpha; actions press on pointerdown, drag on pointermove, release on pointerup/pointercancel
- WIRING thumb: `community--react-aria-css-colorarea` targets thumb
- WIRING x_input: `community--react-aria-css-colorarea` actions key on keydown, input on input; targets xInput
- WIRING y_input: `community--react-aria-css-colorarea` actions key on keydown, input on input; targets yInput
- RULE: value: is the colour, as #rgb, #rrggbb, rgb(), hsl() or hsb(); there is no default colour.
- RULE: It runs the community--react-aria-css-colorarea controller: listen for community--react-aria-css-colorarea:change and :change-end.
