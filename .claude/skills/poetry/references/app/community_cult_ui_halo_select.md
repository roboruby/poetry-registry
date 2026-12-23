# community_cult_ui_halo_select - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_select (`cult_ui_halo_select`)

Class: Community::CultUiHaloSelect::Component - BEM block `community-cult_ui_halo_select`.
- `disabled:` (boolean) - default false - Disables the trigger and the hidden native select.
- `empty_text:` (string) - default "No options." - The message the open list shows when items: is empty.
- `id:` (string) - The trigger's id: a label's for_id points at it, and buttons command the select through it.
- `items:` (any) - default [] - The options, in order: hashes of value:, label: and disabled: (true for one that cannot be picked).
- `loading:` (boolean) - default false - Shows the spinner in the thumb and holds the trigger disabled and busy.
- `name:` (string) - The form field name, carried by Poetry's hidden native select.
- `placeholder:` (string) - default "Select an option" - Shown on the trigger until an option is chosen.
- `selection_flash:` (boolean) - default true - A pick shows a check in the thumb for 560ms before the chevron returns.
- `translucent:` (boolean) - default false - A frosted trigger over two soft glows; false is a solid fill.
- `value:` (string) - The chosen option's value; its label shows on the trigger.
- PART `cult-ui-halo-select` - The root: the state the rim, the trigger and the thumb read; the controller rides here | states: data-translucent=true|false (always - translucent:); data-trailing=chevron|check|spinner (always - what the thumb shows); data-staggering (a pick's label is being spelled in over the value (bare, set by the controller))
- PART `cult-ui-halo-select-frame` - The 1px frame the rim shows through
- PART `cult-ui-halo-select-rim` - The rim layer, clipped to the frame's inner round
- PART `cult-ui-halo-select-glows` - The two soft radial glows, there while translucent
- PART `cult-ui-halo-select-glow-warm` - The pink glow rising from the bottom
- PART `cult-ui-halo-select-glow-cool` - The blue glow falling from the top left
- PART `cult-ui-halo-select-glow` - The rim's bottom half, holding the blobs: brighter while active
- PART `cult-ui-halo-select-blob-primary` - The widest blob, travelling over 6 seconds
- PART `cult-ui-halo-select-blob-secondary` - The warm blob, travelling over 5 seconds
- PART `cult-ui-halo-select-blob-tertiary` - The cool blob, travelling over 4 seconds
- PART `cult-ui-halo-select-overlay` - The pick's label spelled in over the value (aria-hidden)
- PART `cult-ui-halo-select-glyph` - One glyph of the spelled label, written by the controller
- PART `cult-ui-halo-select-indicator` - The thumb at the trigger's end (aria-hidden)
- PART `cult-ui-halo-select-thumb` - The thumb's raised square
- PART `cult-ui-halo-select-spinner` - The spinner, shown while loading
- PART `cult-ui-halo-select-spinner-turn` - The spinner's turning glyph
- PART `cult-ui-halo-select-check` - The check, shown for a moment after a pick
- PART `cult-ui-halo-select-chevron` - The chevron, shown at rest
- PART `cult-ui-halo-select-chevron-turn` - The chevron's glyph, turned while the list is open
- PART `cult-ui-halo-select-item-label` - An option's label, blurring in when the list opens
- PART `cult-ui-halo-select-empty` - The message of an empty list
- WIRING root: `community--cult-ui-halo-select` registers; values loading, disabled, selection_flash; actions changed on poetry:select:change, morphed on turbo:morph-element
- WIRING overlay: `community--cult-ui-halo-select` targets overlay
- RULE: items: is a list of hashes with value:, label: and disabled:; an empty list shows empty_text: in the open list. value: is the chosen option's value.
- RULE: Name it: id: with a poetry_label whose for_id is the id, or aria-label:. id: is the trigger's id, and the id buttons command it through (commandfor:, command: "--load", "--ready" or "--clear").
- RULE: loading: true is the busy state the server renders: the spinner, the trigger disabled and aria-busy.
- RULE: name:, required: and every other keyword go to Poetry's select underneath; class: goes to the root.
