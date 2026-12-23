# community_react_aria_tailwind_colorslider - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_colorslider (`react_aria_tailwind_colorslider`)

Class: Community::ReactAriaTailwindColorslider::Component - BEM block `community-react_aria_tailwind_colorslider`.
- `channel:` (symbol) - one of hue|saturation|lightness|brightness|alpha|red|green|blue, default "hue" - The channel the slider moves: hue, saturation, lightness, brightness, alpha, red, green or blue.
- `color_space:` (symbol) - one of hsl|hsb|rgb - hsl, hsb or rgb; defaults to the value's own space, or the one the channel belongs to.
- `disabled:` (boolean) - default false - Greys the track out and ignores the pointer and keys.
- `label:` (string) - The visible label; defaults to the channel's name.
- `name:` (string) - The form name the channel's value submits under.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal" - horizontal (label and value over the track) or vertical (a 200px track alone).
- `value:` (string) - required - The colour: #rgb(a), #rrggbb(aa), rgb(), hsl() or hsb(), alpha allowed.
- PART `react-aria-tailwind-colorslider` - The slider root: label, value and track
- WIRING root: `community--react-aria-css-colorslider` registers; values channel, space, color, separator, percent
- WIRING track: `community--react-aria-css-colorslider` actions press on pointerdown, drag on pointermove, release on pointerup/pointercancel; targets track
- WIRING thumb: `community--react-aria-css-colorslider` targets thumb
- WIRING output: `community--react-aria-css-colorslider` targets output
- WIRING input: `community--react-aria-css-colorslider` actions key on keydown, entered on input; targets input
- RULE: value: is the colour, as #rgb, #rgba, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb(); there is no default colour.
- RULE: It runs the community--react-aria-css-colorslider controller: listen for community--react-aria-css-colorslider:change and :change-end.
