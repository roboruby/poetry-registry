# community_react_aria_css_progresscircle - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_progresscircle (`react_aria_css_progresscircle`)

Class: Community::ReactAriaCssProgresscircle::Component - BEM block `community-react_aria_css_progresscircle`.
- `indeterminate:` (boolean) - default false - Shows a spinning quarter arc and omits aria-valuenow.
- `label:` (string) - default "Loading" - The accessible name.
- `max:` (float) - default 100 - The value at which the ring is full.
- `size:` (integer) - default 16 - The diameter in pixels.
- `value:` (float) - default 0 - The current value, between 0 and max.
- PART `react-aria-css-progresscircle` - The progressbar root, sized by size:
- PART `react-aria-css-progresscircle-svg` - The SVG that holds both circles
- PART `react-aria-css-progresscircle-track` - The full circle behind the arc
- PART `react-aria-css-progresscircle-arc` - The arc that shows the percentage
- RULE: Always pass label: so the progressbar has an accessible name.
- RULE: indeterminate: true when the amount is unknown; value: is then ignored.
