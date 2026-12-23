# community_react_aria_tailwind_meter - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_meter (`react_aria_tailwind_meter`)

Class: Community::ReactAriaTailwindMeter::Component - BEM block `community-react_aria_tailwind_meter`.
- `label:` (string) - required - The meter's accessible name and visible caption.
- `max:` (integer) - default 100 - The range's upper bound - must exceed min:.
- `min:` (integer) - default 0 - The range's lower bound.
- `value:` (integer) - required - The measured quantity, clamped into min:..max:.
- `value_text:` (string) - Verbatim readout ("46 of 50 GB") replacing the percentage.
- PART `react-aria-tailwind-meter` - The wrapper around poetry_meter, carrying data-level
- PART `react-aria-tailwind-meter-value` - The visible readout, with the alert icon from 80 percent
- RULE: label: is required - it is the meter's accessible name and visible caption.
- RULE: The fill colour follows the range percentage (under 70 success, under 80 warning, else destructive, with an alert icon in the readout); never set it by hand.
