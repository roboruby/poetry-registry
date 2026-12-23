# community_reui_color_picker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_color_picker (`reui_color_picker`)

Class: Community::ReuiColorPicker::Component - BEM block `community-reui_color_picker`.
- `alpha:` (boolean) - default false - Adds the opacity slider and field, and lets the value carry alpha.
- `describedby:` (string) - The id of a description of the trigger or the input.
- `disabled:` (boolean) - default false - Disables every part; the popover does not open.
- `format:` (symbol) - default "hex" - How a change is written: hex, rgb, hsl, hsb or oklch.
- `label:` (string) - Names the trigger or the input, the popover and an inline panel.
- `labelledby:` (string) - The id of a visible label naming them; the trigger keeps its own text in the name.
- `name:` (string) - The form parameter a hidden input submits the value as.
- `placeholder:` (string) - The trigger's and the input's text while empty ("Select color").
- `read_only:` (boolean) - default false - The controls take focus, but nothing changes the value.
- `swatches:` (any) - default [] - Preset colours under the default panel: strings, or { value:, label: } hashes.
- `value:` (string) - The colour: any CSS colour (hex, rgb(), hsl(), hsb(), hwb(), lab(), lch(), oklab(), oklch(), color() or a name). Blank is empty.
- PART `reui-color-picker` - The root: the parts the block writes, the status line and the hidden input | states: data-empty (no value); data-disabled (disabled:); data-read-only (read_only:)
- PART `reui-color-picker-panel` - picker.panel: the controls in a column, a named group when inline | states: data-disabled (disabled:)
- PART `reui-color-picker-area` - picker.area: the saturation and brightness square, a slider by keyboard | states: data-dragging (a pointer is dragging it)
- PART `reui-color-picker-area-hue` - The area's colour at full saturation and brightness, an SVG fill
- PART `reui-color-picker-area-shade` - The white and black fades over the area's hue
- PART `reui-color-picker-area-thumb` - The area's thumb, placed by the foreignObject's x and y
- PART `reui-color-picker-slider` - picker.slider: one channel as a gradient track | states: data-channel=hue|saturation|brightness|lightness|chroma|red|green|blue|alpha (always); data-space=rgb|hsl|hsv|oklch (always); data-orientation=horizontal (always); data-dragging (a pointer is dragging it)
- PART `reui-color-picker-slider-track` - The track's SVG, its gradient stops the colours the channel reaches
- PART `reui-color-picker-slider-thumb` - The slider's thumb, placed by the foreignObject's x
- PART `reui-color-picker-fields` - picker.fields: the format menu and the shown format's fields | states: data-format=hex|rgb|hsl|hsb|oklch (always)
- PART `reui-color-picker-fields-format` - One format's fields; only the shown format's is not hidden | states: data-format=hex|rgb|hsl|hsb|oklch (always)
- PART `reui-color-picker-swatches` - picker.swatch_list: the presets as a listbox | states: data-empty (no swatch is the keyboard's yet); data-shape=square|circle (always)
- PART `reui-color-picker-swatch-item` - One preset, an option selected while it is the value | states: data-selected (it is the value); data-active (the keyboard is on it)
- PART `reui-color-picker-swatch` - picker.swatch: a colour chip, the value's unless color: is given | states: data-empty (no colour); data-shape=square|circle (always)
- PART `reui-color-picker-value` - picker.value_text: the value as text, or the placeholder | states: data-placeholder (no value)
- PART `reui-color-picker-input` - picker.input: the typable field and its swatch button
- PART `reui-color-picker-copy` - picker.copy: copies the value in the shown format | states: data-copied (it shows the check)
- PART `reui-color-picker-clear` - picker.clear: empties the value
- PART `reui-color-picker-eye-dropper` - picker.eye_dropper: samples a colour from the screen, hidden without one
- PART `reui-color-picker-status` - The live region that says Copied
- PART `reui-color-picker-field` - The hidden input that carries the value for a form, with name:
- WIRING root: `community--reui-color-picker` registers; values value, format, alpha, labels; actions pickFormat on poetry:menu:change, opened on poetry:popover:open, morphed on turbo:morph-element
- RULE: value: is any CSS colour; format: (hex, rgb, hsl, hsb, oklch) is how a change is written; alpha: true adds the opacity slider and field. With no block the picker is a trigger and its popover.
- RULE: The block yields the picker: picker.panel renders the controls inline; picker.trigger or picker.input opens the popover, whose options and panel picker.popover sets; picker.area, picker.slider(channel:), picker.fields, picker.channel_input(channel:), picker.swatch_list(colors:), picker.swatch, picker.value_text, picker.copy, picker.clear and picker.eye_dropper arrange the parts freely.
- RULE: Listen for community--reui-color-picker:change (detail { value }) on every change and :commit when an interaction ends; give it name: inside a form and a hidden input submits the value.
- RULE: An element with data-reui-color-picker-for: the picker's id follows it: --reui-color-picker-value and --reui-color-picker-foreground on it, and the text of a data-reui-color-picker-text template.
- RULE: Community::ReuiColorPicker::Component.parse_color, format_color, foreground_color, color_in_srgb? and contrast_ratio are the colour helpers for the server.
