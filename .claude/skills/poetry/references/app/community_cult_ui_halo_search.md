# community_cult_ui_halo_search - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_search (`cult_ui_halo_search`)

Class: Community::CultUiHaloSearch::Component - BEM block `community-cult_ui_halo_search`.
- `disabled:` (boolean) - default false - Disables the field and Clear.
- `frame:` (string) - The Turbo Frame the form's answer renders in (data-turbo-frame on the form).
- `label:` (string) - The field's accessible name; "Search" when blank.
- `loading:` (boolean) - default false - A search is running: the field is read-only with its text hidden, the loading line fades in over it, a spinner takes Clear's place and the avatar quickens.
- `loading_char_duration:` (float) - default 0.36 - Seconds each letter of the loading line takes to fade in.
- `loading_stagger:` (float) - default 0.038 - Seconds between the loading line's letters.
- `loading_text:` (string) - default "Searching…" - The line spelled in while loading.
- `loading_timeout:` (float) - default 0.0 - Seconds after which a search started here gives the field back; 0 waits for the answer.
- `name:` (string) - default "q" - The query's param key.
- `placeholder:` (string) - default "Ask anything or search" - The hint spelled in, letter by letter, while the field is empty.
- `translucent:` (boolean) - default false - A frosted fill the rim's blobs show through (always so while loading).
- `url:` (string) - Where the GET form sends the query; without it there is no form and the search event is the search.
- `value:` (string) - The query to open with.
- PART `cult-ui-halo-search` - The root, holding the state its layers read | states: data-loading=true|false (always - loading:, or a search on its way); data-empty=true|false (always - the field holds nothing); data-translucent=true|false (always - translucent:, then each --toggle-translucent); data-typing (for 420 ms after each keystroke (controller-set): the avatar quickens); data-deleting (while cleared text blurs away (controller-set): the rim turns warm and quick)
- PART `cult-ui-halo-search-frame` - The 1px frame the rim shows through
- PART `cult-ui-halo-search-rim` - The rim layer, clipped to the pill
- PART `cult-ui-halo-search-glow` - The rim's bottom half: its opacity rises with focus, frost and a clear
- PART `cult-ui-halo-search-blob-primary` - The widest blob, travelling over 6 seconds (2.35 while clearing)
- PART `cult-ui-halo-search-blob-secondary` - The warm blob, travelling over 5 seconds (2 while clearing)
- PART `cult-ui-halo-search-blob-tertiary` - The cool blob, travelling over 4 seconds (1.65 while clearing)
- PART `cult-ui-halo-search-surface` - The pill: the form with url:, else a div; aria-busy while loading
- PART `cult-ui-halo-search-field-box` - The field and the lines spelled over it
- PART `cult-ui-halo-search-field` - The text input
- PART `cult-ui-halo-search-placeholder` - The placeholder's letters, shown while the field is empty
- PART `cult-ui-halo-search-loading-line` - The loading line's letters, shown while loading
- PART `cult-ui-halo-search-loading-label` - The loading line for screen readers, visually hidden
- PART `cult-ui-halo-search-letter` - One letter, fading in after the ones before it
- PART `cult-ui-halo-search-ghost` - The cleared text's overlay, filled by the controller while it blurs away
- PART `cult-ui-halo-search-ghost-clip` - The overlay's row, clipped to a pill
- PART `cult-ui-halo-search-ghost-text` - The cleared text: the controller writes one cult-ui-halo-search-ghost-letter span per letter
- PART `cult-ui-halo-search-trailing` - The round slot Clear and the spinner share, shown while there is text or loading
- PART `cult-ui-halo-search-clear-slot` - Clear's place, hidden while loading
- PART `cult-ui-halo-search-spinner` - The round slot's spinner, shown in Clear's place while loading
- PART `cult-ui-halo-search-spinner-icon` - The turning ring
- WIRING root: `community--cult-ui-halo-search` registers; values loading, loading_timeout; actions command on command, morphed on turbo:morph-element
- WIRING surface: `community--cult-ui-halo-search` actions submit on submit, settled on turbo:submit-end; targets surface
- WIRING field: `community--cult-ui-halo-search` actions changed on input, keydown on keydown; targets field
- WIRING clear: `community--cult-ui-halo-search` actions clear on click; targets clear
- WIRING ghost: `community--cult-ui-halo-search` targets ghost
- WIRING ghost_text: `community--cult-ui-halo-search` targets ghostText
- RULE: url: makes the field a GET form that Enter submits, the query named name: ("q"); frame: names the Turbo Frame the results render in. Without url: the community--cult-ui-halo-search:search event (detail.value) is the whole of a search.
- RULE: A search shows Searching… at once. It ends with the form's answer (turbo:submit-end), when the server renders the field again, on Clear, after loading_timeout: seconds, or when a script writes data-community--cult-ui-halo-search-loading-value="false" on the root.
- RULE: Clear empties the field, ends loading and dispatches community--cult-ui-halo-search:clear; it shows only while the field holds text and loading is off.
- RULE: A page button flips the frosted fill with command: "--toggle-translucent" and commandfor: the field's id; one that carries aria-pressed is kept in step.
