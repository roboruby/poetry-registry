# community_astryx_component_progress_bar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_progress_bar (`astryx_component_progress_bar`)

Class: Community::AstryxComponentProgressBar::Component - BEM block `community-astryx_component_progress_bar`.
- `disabled:` (boolean) - default false - Dims the track and fill to half.
- `indeterminate:` (boolean) - default false - The amount is not known: a segment slides along the track.
- `label:` (string) - required - The bar's accessible name and, unless label_hidden:, its caption.
- `label_hidden:` (boolean) - default false - Keeps label: as the name only, with no visible caption.
- `marks:` (any) - default [] - Target ticks: [{ value:, label: }], each shown in a tooltip.
- `max:` (any) - default 100 - The completion value. Zero or less draws an empty bar.
- `value:` (any) - default 0 - The current progress, held to 0..max:. A number that is not finite counts as 0.
- `value_format:` (string) - The value's words over %{value} and %{max}, such as "%{value} of %{max}"; also the aria-valuetext.
- `value_label:` (boolean) - default false - Shows the value at the end of the label row.
- `variant:` (symbol) - one of accent|success|warning|error|info|neutral, default "accent" - :accent, :success, :warning, :error, :info or :neutral.
- PART `astryx-component-progress-bar` - The column holding the progress and its marks | states: data-variant=accent|success|warning|error|info|neutral (always); data-disabled (disabled: true); data-indeterminate (indeterminate: true); data-label-hidden (label_hidden: true)
- PART `astryx-component-progress-bar-mark` - A target tick on the track, outside the progressbar | states: data-placement=fill|track (always)
- RULE: label: names the bar and is required; label_hidden: true keeps the name and draws no caption.
- RULE: Pass value_label: true to show the value at the row's end; value_format: "%{value} of %{max}" words it.
- RULE: Pass indeterminate: true when the amount is not known; it has no value, readout or marks.
- RULE: marks: [{ value:, label: }] draws target ticks with a tooltip; a mark's value is on the 0..max: scale.
