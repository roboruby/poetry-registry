# community_astryx_component_slider - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_slider (`astryx_component_slider`)

Class: Community::AstryxComponentSlider::Component - BEM block `community-astryx_component_slider`.
- `description:` (string) - Help text under the label, which also describes the thumbs.
- `disabled:` (boolean) - default false - Dims the slider and refuses every change; the thumbs keep their tab stop and post nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the track on hover and keyboard focus.
- `id:` (string) - required - The slider's DOM id; the label's, description's, status's and other ids start with it.
- `label:` (string) - required - The label, which names the thumb (or the range's group).
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `marks:` (any) - default [] - Ticks across the track: [{ value:, label: }], the label optional.
- `max:` (float) - default 100.0 - The track's upper bound.
- `min:` (float) - default 0.0 - The track's lower bound.
- `min_steps_between_thumbs:` (integer) - default 0 - A range's least gap, in steps.
- `name:` (string) - required - The form name: one thumb posts name, a range posts name[] twice.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal" - horizontal, or vertical: a 160px track, its minimum at the bottom.
- `required:` (boolean) - default false - Shows the Required mark and describes the thumbs as required.
- `status:` (symbol) - one of error|warning|success - error, warning or success; error sets aria-invalid on every thumb.
- `status_message:` (string) - The status's message, under the slider with its glyph.
- `step:` (float) - default 1.0 - The step a key moves a thumb by and the grid a value snaps to.
- `value:` (any) - One thumb's value, held to min:..max:; min: when absent.
- `value_display:` (symbol) - one of tooltip|text|none, default "tooltip" - tooltip shows the value in a bubble on hover, keyboard focus and drag; text shows it at the row's end; none shows nothing.
- `value_format:` (string) - The value's words, with %{value} for the number ("%{value}°F"); also aria-valuetext.
- `values:` (any) - A range: [low, high], two thumbs.
- PART `astryx-component-slider` - The row holding the control and the value as text | states: data-orientation=horizontal|vertical (always); data-value-display=tooltip|text|none (always: what shows the value (none while a disabled message shows)); data-disabled=true (set when disabled: is); data-mark-labels=true (set when a horizontal slider's marks have labels)
- PART `astryx-component-slider-control` - Poetry's slider and the marks over it; a range's group, named by the label. With disabled_message: it is the tooltip's trigger and takes that slot
- PART `astryx-component-slider-marks` - The ticks and their labels, hidden from assistive technology
- PART `astryx-component-slider-mark` - A tick across the track | states: data-filled=true (set where the fill reaches the tick)
- PART `astryx-component-slider-mark-label` - A tick's label under it; a press sets the nearest thumb to its value
- PART `astryx-component-slider-text` - value_display: :text: the value at the row's end
- PART `astryx-component-slider-reserve` - The text's widest width, unseen, so the track keeps one length
- PART `astryx-component-slider-value` - The value's words in the text
- PART `astryx-component-slider-required` - The hidden "Required" that describes a required slider's thumbs
- PART `astryx-component-slider-reason` - The disabled message's hidden copy, which describes the thumbs
- WIRING root: `community--astryx-component-slider` registers; values value_format, range_format, disabled
- RULE: Pass value: for one thumb or values: [low, high] for a range; name: posts name or name[] per thumb.
- RULE: value_format: is a format string holding %{value} ("%{value}°F"); it words the shown value and aria-valuetext.
- RULE: Explain a disabled slider with disabled_message:, never by wrapping it in a tooltip.
- RULE: Listen for poetry:slider:change (every move) and poetry:slider:commit (once per gesture) on the slider.
