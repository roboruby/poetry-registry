# community_cult_ui_halo_segmented - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_segmented (`cult_ui_halo_segmented`)

Class: Community::CultUiHaloSegmented::Component - BEM block `community-cult_ui_halo_segmented`.
- `disabled:` (boolean) - default false - Disables every option.
- `items:` (any) - The options, a list of { value:, label:, disabled: } hashes: value: is what the change event carries, label: the option's text (the value when blank), disabled: true keeps it from being chosen.
- `label:` (string) - The control's accessible name.
- `translucent:` (boolean) - default true - A frosted track the rim shows through; false paints it solid.
- `value:` (string) - The chosen option's value; the first option's when blank. A value no option has leaves none chosen and no thumb.
- PART `cult-ui-halo-segmented` - The pill frame the rim shows through; the controller rides here | states: data-translucent=true|false (always - translucent:); data-placed (the controller has placed the thumb under the chosen option, which shows it and lets it move)
- PART `cult-ui-halo-segmented-rim` - The rim layer, clipped to the frame's pill
- PART `cult-ui-halo-segmented-glow` - The rim's lower half, holding the blobs
- PART `cult-ui-halo-segmented-blob-primary` - The wide blob, travelling over 6 seconds
- PART `cult-ui-halo-segmented-blob-secondary` - The warm blob, travelling over 5 seconds
- PART `cult-ui-halo-segmented-surface` - The bordered frosted track
- PART `cult-ui-halo-segmented-track` - The padded row holding the thumb and the options
- PART `cult-ui-halo-segmented-thumb` - The raised pill under the chosen option, placed by the controller | vars: --cult-ui-halo-segmented-thumb-x (the thumb's offset from the track's left edge, written by the controller); --cult-ui-halo-segmented-thumb-width (the thumb's width, the chosen option's, written by the controller)
- PART `toggle-group` - Poetry's toggle group: the radiogroup of options, laid over the thumb
- WIRING root: `community--cult-ui-halo-segmented` registers; actions change on poetry:toggle-group:change, morphed on turbo:morph-element
- WIRING track: `community--cult-ui-halo-segmented` targets track
- WIRING thumb: `community--cult-ui-halo-segmented` targets thumb
- RULE: items: is a list of { value:, label:, disabled: } hashes; value: is the chosen item's value, the first item's when blank. Name the control with label:.
- RULE: One item is always chosen: pressing the chosen item again keeps it. A new choice dispatches community--cult-ui-halo-segmented:change with detail { value }; listen for that, not for the toggle group's own event.
- RULE: An element whose data-cult-ui-halo-segmented-for names the root's id shows the chosen value as its text.
