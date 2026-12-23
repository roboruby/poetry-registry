# community_react_aria_css_colorpicker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_colorpicker (`react_aria_css_colorpicker`)

Class: Community::ReactAriaCssColorpicker::Component - BEM block `community-react_aria_css_colorpicker`.
- `label:` (string) - The text beside the swatch on the button.
- `open:` (boolean) - default false - Server-renders the popover open.
- `value:` (string) - required - The colour, #rgb or #rrggbb; there is no default colour.
- PART `react-aria-css-colorpicker` - The picker: the trigger button and its popover
- PART `react-aria-css-colorpicker-button` - The trigger: the swatch and the label
- PART `react-aria-css-colorpicker-dialog` - The popover's controls column
- WIRING panel: `community--react-aria-css-colorpicker` registers; values hue, saturation, brightness, swatch
- RULE: value: is the colour as #rgb or #rrggbb; label: is the text beside the swatch.
- RULE: Listen for community--react-aria-css-colorpicker:change; detail.value is the colour as #RRGGBB.
