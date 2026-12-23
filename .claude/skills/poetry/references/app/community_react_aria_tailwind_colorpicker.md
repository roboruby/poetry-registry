# community_react_aria_tailwind_colorpicker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_colorpicker (`react_aria_tailwind_colorpicker`)

Class: Community::ReactAriaTailwindColorpicker::Component - BEM block `community-react_aria_tailwind_colorpicker`.
- `label:` (string) - The text beside the swatch on the button.
- `open:` (boolean) - default false - Server-renders the popover open.
- `value:` (string) - required - The colour, #rgb or #rrggbb; there is no default colour.
- PART `react-aria-tailwind-colorpicker` - The picker: the trigger button and its popover
- PART `react-aria-tailwind-colorpicker-button` - The trigger: the swatch and the label
- PART `react-aria-tailwind-colorpicker-dialog` - The popover's controls column
- WIRING panel: `community--react-aria-css-colorpicker` registers; values hue, saturation, brightness, swatch
- RULE: value: is the colour as #rgb or #rrggbb; label: is the text beside the swatch.
- RULE: It runs the community--react-aria-css-colorpicker controller: listen for community--react-aria-css-colorpicker:change; detail.value is the colour as #RRGGBB.
