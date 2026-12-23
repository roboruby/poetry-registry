# community_cult_ui_color_picker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_color_picker (`cult_ui_color_picker`)

Class: Community::CultUiColorPicker::Component - BEM block `community-cult_ui_color_picker`.
- `hue_label:` (string) - default "Hue" - The hue slider's accessible name.
- `label:` (string) - default "Color" - The text field's label, read by screen readers, and the panel's name.
- `name:` (string) - When given, a hidden input of this name carries the colour as hsl(h, s%, l%).
- `placeholder:` (string) - default "#RRGGBB or hsl(h, s%, l%)" - The text field's placeholder.
- `presets_label:` (string) - default "Presets" - The preset group's accessible name.
- `value:` (string) - default "#000000" - The colour: #RRGGBB, hsl(h, s%, l%) or another CSS colour.
- PART `cult-ui-color-picker` - The root around the trigger, the popover and the hidden input
- PART `cult-ui-color-picker-swatch` - A round or square swatch painted with the colour
- PART `cult-ui-color-picker-text` - The trigger's text: the colour, cut to 20 characters
- PART `cult-ui-color-picker-body` - The panel's column: plane, hue, field and presets
- PART `cult-ui-color-picker-plane` - The saturation and lightness plane over the hue
- PART `cult-ui-color-picker-handle` - The plane's round handle at s% and 100 - l%
- PART `cult-ui-color-picker-hue` - The hue slider on its rainbow track
- PART `cult-ui-color-picker-field` - The text field and its swatch
- PART `cult-ui-color-picker-presets` - The six-column grid of preset colours
- WIRING root: `community--cult-ui-color-picker` registers; values color; actions opened on poetry:popover:open
- RULE: value: takes #RRGGBB, hsl(h, s%, l%) (spaces work: hsl(240 10% 3.9%)) or any CSS colour; hex shows upper-case and hsl rounded to whole numbers, as the trigger's text.
- RULE: Listen for community--cult-ui-color-picker:change (detail.value as hsl(h.0, s.0%, l.0%), detail.hex), or pass name: and a hidden input carries the same hsl text in a host form.
- RULE: The plane takes clicks only, and the text field applies a full #RRGGBB or hsl(h, s%, l%) as it is typed.
