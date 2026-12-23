# community_cult_ui_prompt_composer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_prompt_composer (`cult_ui_prompt_composer`)

Class: Community::CultUiPromptComposer::Component - BEM block `community-cult_ui_prompt_composer`.
- `attach:` (boolean) - default false - Shows the paperclip, which dispatches the attach event.
- `auto_grow:` (boolean) - default true - The field grows with its text up to max_height:, then scrolls.
- `disabled:` (boolean) - default false - Disables the field, Send and the paperclip.
- `label:` (string) - The field's accessible name; "Message" when blank.
- `loading:` (boolean) - default false - A reply is on its way: the field is read-only with its text hidden, the loading line fades in over it, a spinner takes Send's place and the avatar quickens.
- `loading_char_duration:` (float) - default 0.36 - Seconds each letter of the loading line takes to fade in.
- `loading_stagger:` (float) - default 0.038 - Seconds between the loading line's letters.
- `loading_text:` (string) - default "Sending…" - The line spelled in while loading.
- `max_height:` (integer) - default 280 - The tallest the field grows, in pixels.
- `name:` (string) - default "message" - The field's param key.
- `placeholder:` (string) - default "Write a prompt…" - The hint spelled in, letter by letter, while the field is blank.
- `rows:` (integer) - default 4 - The field's height in lines before it grows.
- `translucent:` (boolean) - default false - A frosted fill the rim's blobs show through (always so while loading).
- `url:` (string) - Where the form posts the field; without it there is no form and the send event is the send.
- `value:` (string) - A draft to open with.
- PART `cult-ui-prompt-composer` - The root, holding the state its layers read | states: data-loading=true|false (always - loading:, or a post on its way); data-empty=true|false (always - the field holds nothing but whitespace); data-translucent=true|false (always - translucent:); data-typing (for 420 ms after each keystroke (controller-set): the avatar quickens)
- PART `cult-ui-prompt-composer-frame` - The 1px frame the rim shows through
- PART `cult-ui-prompt-composer-backdrop` - The two faint orbs behind the surface, clipped to the frame
- PART `cult-ui-prompt-composer-orb-a` - The pink orb, drifting over 18 seconds
- PART `cult-ui-prompt-composer-orb-b` - The cyan orb, drifting over 22 seconds
- PART `cult-ui-prompt-composer-veil` - The background's soft veil over the orbs
- PART `cult-ui-prompt-composer-rim` - The rim layer, clipped to the frame's corners
- PART `cult-ui-prompt-composer-glow` - The rim's bottom 58%: its opacity rises while the field has focus
- PART `cult-ui-prompt-composer-blob-primary` - The widest blob, travelling over 6 seconds
- PART `cult-ui-prompt-composer-blob-secondary` - The warm blob, travelling over 5 seconds
- PART `cult-ui-prompt-composer-blob-tertiary` - The cool blob, travelling over 4 seconds
- PART `cult-ui-prompt-composer-surface` - The surface: the form with url:, else a div; aria-busy while loading
- PART `cult-ui-prompt-composer-row` - The avatar beside the field
- PART `cult-ui-prompt-composer-field-box` - The field and the lines spelled over it
- PART `cult-ui-prompt-composer-field` - The textarea
- PART `cult-ui-prompt-composer-placeholder` - The placeholder's letters, shown while the field is blank
- PART `cult-ui-prompt-composer-loading-line` - The loading line's letters, shown while loading
- PART `cult-ui-prompt-composer-loading-label` - The loading line for screen readers, visually hidden
- PART `cult-ui-prompt-composer-letter` - One letter, fading in after the ones before it
- PART `cult-ui-prompt-composer-footer` - The row under the hairline: the paperclip and Send
- PART `cult-ui-prompt-composer-trailing` - The round slot Send and the spinner share
- PART `cult-ui-prompt-composer-spinner` - The round slot's spinner, shown in Send's place while loading
- PART `cult-ui-prompt-composer-spinner-icon` - The turning ring
- PART `cult-ui-prompt-composer-send-slot` - Send's place, hidden while loading
- WIRING root: `community--cult-ui-prompt-composer` registers; values loading, auto_grow, max_height; actions morphed on turbo:morph-element
- WIRING surface: `community--cult-ui-prompt-composer` actions submit on submit, settled on turbo:submit-end; targets surface
- WIRING field: `community--cult-ui-prompt-composer` actions changed on input, keydown on keydown; targets field
- WIRING send: `community--cult-ui-prompt-composer` actions press on click; targets send
- WIRING attach: `community--cult-ui-prompt-composer` actions attach on click; targets attach
- RULE: url: is where the form posts the field, named name: ("message"); without url: there is no form and the community--cult-ui-prompt-composer:send event (detail.value) is the whole of a send.
- RULE: Render loading: true from your own record while the reply is written. After a post the composer shows Sending… at once and keeps it until the server renders the composer again, so answer the post by rendering it (a Turbo Stream replace or a morph) and render it without loading: when the reply is done.
- RULE: attach: true shows the paperclip, which only dispatches community--cult-ui-prompt-composer:attach for the host's own picker.
- RULE: Cmd/Ctrl+Enter sends and Enter alone breaks the line; Send is disabled while the field is blank.
