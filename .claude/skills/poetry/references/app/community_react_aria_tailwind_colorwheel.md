# community_react_aria_tailwind_colorwheel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_colorwheel (`react_aria_tailwind_colorwheel`)

Class: Community::ReactAriaTailwindColorwheel::Component - BEM block `community-react_aria_tailwind_colorwheel`.
- `disabled:` (boolean) - default false - Greys the wheel out and ignores input.
- `hue:` (integer) - default 0 - The hue in degrees, 0 to 359.
- `label:` (string) - default "Hue" - The slider's accessible name.
- `name:` (string) - The form field name the hue submits under.
- PART `react-aria-tailwind-colorwheel` - The wheel root
- PART `react-aria-tailwind-colorwheel-track` - The conic hue ring over the checkerboard
- PART `react-aria-tailwind-colorwheel-thumb` - Places the thumb on the ring at the hue
- WIRING root: `community--react-aria-css-colorwheel` registers; actions press on pointerdown, move on pointermove, release on pointerup, release on pointercancel
- WIRING thumb: `community--react-aria-css-colorwheel` targets thumb
- WIRING input: `community--react-aria-css-colorwheel` actions step on keydown, entered on input; targets input
- RULE: hue: is degrees from 0 to 359, 0 red at three o'clock, increasing clockwise.
- RULE: Listen for community--react-aria-css-colorwheel:change (detail { hue, color }) or submit name: with a form; there is no callback option.
