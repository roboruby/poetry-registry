# community_cult_ui_halo_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_input (`cult_ui_halo_input`)

Class: Community::CultUiHaloInput::Component - BEM block `community-cult_ui_halo_input`.
- `disabled:` (boolean) - default false - Disables the field.
- `input_class:` (string) - Classes added to the field.
- `invalid:` (boolean) - default false - Marks the field aria-invalid and turns the border and ring destructive.
- `multiline:` (boolean) - default false - A textarea (rows 4, growing with its text) in place of the one-line input.
- `name:` (string) - The submitted param name.
- `placeholder:` (string) - Hint text shown while the field is empty.
- `row_class:` (string) - Classes added to the row that holds the field and its slots.
- `rows:` (integer) - default 4 - The textarea's visible rows (multiline).
- `translucent:` (boolean) - default true - A frosted fill the rim's glows show through; false is a solid fill.
- `type:` (string) - default "text" - The native type of the one-line input.
- `value:` (string) - The field's value.
Slots: leading (An icon or short content before the field (one-line form).), trailing (An icon or short content after the field (one-line form).).
- PART `cult-ui-halo-input` - The frame: the 1px rim box, holding the state its layers read | states: data-translucent=true|false (always - translucent:); data-invalid=true|false (always - invalid: or aria-invalid); data-multiline=true|false (always - multiline:)
- PART `cult-ui-halo-input-rim` - The rim layer, clipped to the frame's round
- PART `cult-ui-halo-input-glows` - The two soft radial glows, there while translucent
- PART `cult-ui-halo-input-glow-warm` - The pink glow rising from the bottom
- PART `cult-ui-halo-input-glow-cool` - The blue glow falling from the top left
- PART `cult-ui-halo-input-glow` - The rim's bottom half, holding the blobs
- PART `cult-ui-halo-input-blob-primary` - The wide blob, travelling over 6 seconds
- PART `cult-ui-halo-input-blob-secondary` - The warm blob, travelling over 5 seconds
- PART `cult-ui-halo-input-surface` - The bordered fill, with the focus ring
- PART `cult-ui-halo-input-content` - The layer that keeps the row above the surface's highlight
- PART `cult-ui-halo-input-row` - The padded row holding the field and its slots
- PART `cult-ui-halo-input-leading` - The slot before the field
- PART `cult-ui-halo-input-trailing` - The slot after the field
- RULE: type:, name:, value:, placeholder:, disabled:, rows: and every other keyword (id:, aria:, data:) go to the field; class: goes to the frame. Give the field a name with a poetry_label for its id or an aria-label.
- RULE: invalid: or aria: { invalid: true } turns the border and ring destructive.
- RULE: with_leading and with_trailing put an icon or a control in the one-line row; the multiline form has no slots.
