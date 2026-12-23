# community_cult_ui_halo_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_button (`cult_ui_halo_button`)

Class: Community::CultUiHaloButton::Component - BEM block `community-cult_ui_halo_button`.
- `disabled:` (boolean) - default false - Disables the button.
- `href:` (string) - Renders the button as a link to this address.
- `label:` (string) - The accessible name, for a button whose content is not text.
- `loading:` (boolean) - default false - Pending: aria-busy, the button disabled, loading_text: in place of the label and a round spinner after it.
- `loading_char_duration:` (float) - default 0.36 - Seconds each letter of the loading text takes to fade in.
- `loading_stagger:` (float) - default 0.038 - Seconds between the loading text's letters.
- `loading_text:` (string) - default "Working…" - The label shown while loading.
- `stagger_label:` (boolean) - default true - Fades a plain-text label in letter by letter; ignored for a label with markup.
- `translucent:` (boolean) - default true - A frosted face the rim shows through; false paints it solid in the card colour.
- `type:` (symbol) - default "button" - The native button type.
- PART `cult-ui-halo-button` - The wrapper holding the rim and the button | states: data-translucent=true|false (always - translucent:); data-loading=true|false (always - loading:)
- PART `cult-ui-halo-button-frame` - The 1px pill frame the rim shows through
- PART `cult-ui-halo-button-rim` - The rim layer, clipped to the pill
- PART `cult-ui-halo-button-glow` - The rim's bottom half: its opacity rises while the button is hovered or focused
- PART `cult-ui-halo-button-blob-primary` - The widest blob, travelling over 6 seconds
- PART `cult-ui-halo-button-blob-secondary` - The warm blob, travelling over 5 seconds
- PART `cult-ui-halo-button-blob-tertiary` - The cool blob, travelling over 4 seconds
- PART `cult-ui-halo-button-label` - The label's box, centred in the face
- PART `cult-ui-halo-button-letters` - A label spelled in letter by letter, hidden from screen readers
- PART `cult-ui-halo-button-letter` - One letter of the label
- PART `cult-ui-halo-button-text` - A label shown as it is
- PART `cult-ui-halo-button-trailing` - The round slot after the label, rendered while loading
- PART `cult-ui-halo-button-spinner` - The round disc holding the spinner
- PART `cult-ui-halo-button-spinner-icon` - The turning ring
- RULE: The block is the label: a plain string fades in letter by letter, anything with markup (an icon and text) is shown as it is.
- RULE: Show a pending action with loading: true and loading_text:, set by the server, never a disabled button with a hand-made spinner.
- RULE: type:, href:, disabled:, label: and every other keyword (data:, aria:, id:) go to the button; class: goes to the wrapper.
