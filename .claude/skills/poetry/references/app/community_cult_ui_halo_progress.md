# community_cult_ui_halo_progress - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_progress (`cult_ui_halo_progress`)

Class: Community::CultUiHaloProgress::Component - BEM block `community-cult_ui_halo_progress`.
- `label:` (string) - The bar's accessible name, printed above it in the caption row. Without one the name is Progress and nothing is printed.
- `max:` (integer) - default 100 - The amount that fills the bar.
- `show_value:` (boolean) - default false - Prints the value as a percent at the end of the caption row. Never printed while the amount is not known.
- `translucent:` (boolean) - default true - A frosted track the rim shows through; false paints it solid.
- `value:` (integer) - The amount from 0 to max:. Leave it out when the amount is not known: a gradient strip slides along the track.
- PART `cult-ui-halo-progress` - The root: the caption row over the framed bar | states: data-translucent=true|false (always - translucent:); data-indeterminate (the amount is not known)
- PART `cult-ui-halo-progress-row` - The caption row, drawn when there is a label or a readout to show
- PART `cult-ui-halo-progress-label` - The label
- PART `cult-ui-halo-progress-value` - The value as a percent
- PART `cult-ui-halo-progress-frame` - The 1px frame the rim shows through, round the bar
- PART `cult-ui-halo-progress-rim` - The rim layer, clipped to the frame's pill
- PART `cult-ui-halo-progress-glow` - The rim's lower half
- PART `cult-ui-halo-progress-blob` - The blob travelling across the glow over 5.5 seconds
- PART `progress` - Poetry's progress bar, its track and fill restyled by this item
- RULE: value: is the amount from 0 to max:; leave it out (nil) when the amount is not known: the bar then slides a strip along the track and has no aria-valuenow.
- RULE: label: is the bar's accessible name and, with show_value:, the caption above it; without a label or a value readout nothing is drawn above the bar.
- RULE: To change the amount in the browser, set the fill's width (the progress-indicator part): it moves on a spring.
