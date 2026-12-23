# community_astryx_component_tokenizer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_tokenizer (`astryx_component_tokenizer`)

Class: Community::AstryxComponentTokenizer::Component - BEM block `community-astryx_component_tokenizer`.
- `autofocus:` (boolean) - default false - Focuses the input when the page loads.
- `clear:` (boolean) - default false - Shows a Clear all button at the field's end while a token shows.
- `create:` (boolean) - default false - Offers a Create "query" row, after the matches, for text no item or token holds.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stop, reads only, posts nothing and removes nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the field and the input's description.
- `empty_text:` (string) - What the list says when nothing matches ("No results found").
- `entries_on_focus:` (boolean) - default false - Opens the list on focus, before anything is typed, and keeps it open after each pick.
- `id:` (string) - required - The input's DOM id: the label's for, and the start of every other id the tokenizer renders.
- `items:` (any) - default [] - The source: hashes of id:, label: and optionally description:, icon: (a Lucide name), keywords: and color: (its token's colour).
- `label:` (string) - required - The field's label, always rendered for assistive technology; it also names the token group.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:).
- `loading:` (boolean) - default false - Shows a spinner named Loading at the field's end and marks the input busy.
- `max_entries:` (integer) - The most tokens: at the limit the input hides and the list shuts.
- `max_menu_items:` (integer) - default 10 - The most rows the list shows.
- `min_query_length:` (integer) - default 1 - The shortest query that searches.
- `name:` (string) - The form param: name[] after a blank name[], one per chosen id.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - The input's placeholder while no token shows.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the input.
- `size:` (symbol) - one of sm|md|lg, default "md" - The field's height: sm 28px, md 32px, lg 36px; the tokens and rows follow.
- `start_icon:` (symbol) - format: icon-name - An icon at the field's start, by its Lucide name.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `token_overflow:` (symbol) - one of none|unfocused_inline, default "none" - none lets the tokens wrap; unfocused_inline keeps an unfocused field to one line with "+N more", and focus shows every token.
- `value:` (any) - default [] - The chosen ids in order; a { id:, label:, color: } hash stands for a value items: does not hold.
Slots: end_content (Content at the field's end, before the clear button: an action button, a count.).
- PART `astryx-component-tokenizer` - The control: the field box, the posted fields and the list, inside the field's column | states: data-size=sm|md|lg (always - the field's height); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-has-value (a token shows (the controller flips it)); data-at-max (the tokens reach max_entries: (the controller flips it)); data-overflow=unfocused-inline (set when token_overflow: is unfocused_inline); data-focused (focus is inside the field (the controller sets it)); data-truncated (an unfocused unfocused_inline field held to one line (the controller sets it)); data-open (the list is open)
- PART `astryx-component-tokenizer-box` - The bordered field, role=group named by the label: the start icon, the tokens, the input and the end lane
- PART `astryx-component-tokenizer-start` - The start icon
- PART `astryx-component-tokenizer-more` - The "+N more" text of a truncated field
- PART `astryx-component-tokenizer-input` - The text input, role=combobox
- PART `astryx-component-tokenizer-end` - The end lane at the first row's end: the spinner, the end content, Clear all and the status glyph
- PART `astryx-component-tokenizer-end-content` - The host's end content
- PART `astryx-component-tokenizer-clear` - The Clear all button, shown while a token shows
- PART `astryx-component-tokenizer-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-tokenizer-values` - The hidden fields posting name[]
- PART `astryx-component-tokenizer-template` - The <template> of a token the browser adds, or a host's script writes
- PART `astryx-component-tokenizer-menu` - The popup, a manual popover placed under the field | states: data-open (the list is open); data-closed (the list is shut)
- PART `astryx-component-tokenizer-list` - The listbox, named Search results
- PART `astryx-component-tokenizer-empty` - The no-matches message, an option that cannot be chosen
- PART `astryx-component-tokenizer-option` - One row, role=option | states: data-value (always - the item's id); data-label (always - the text the filter matches: the label, then the keywords); data-color (set when the item has color: - the colour its token takes); data-highlighted (the keyboard or pointer highlight); data-create (the Create "query" row)
- PART `astryx-component-tokenizer-item` - A row's content: the icon, then the label over the description
- PART `astryx-component-tokenizer-glyph-template` - With live_status: the status glyph of one status, which the field's controller stamps in the glyph's place | states: data-status=error|warning|success (always - the status it holds); data-plain (the tooltip variant's glyph for a status with no message)
- WIRING root: `poetry--core--popper` (unless disabled) registers; values side, align, side_offset | `community--astryx-component-tokenizer` registers; values name, disabled, max_entries, max_menu_items, min_query_length, entries_on_focus, creatable, overflow, placeholder, words; actions entered on focusin, left on focusout, removed on community--astryx-component-token:remove, morphed on turbo:morph-element | `community--astryx-component-field` targets edge (if live_status)
- WIRING status: `community--astryx-component-field` targets glyph (if live_status)
- WIRING glyph_template: `community--astryx-component-field` targets glyphTemplate
- WIRING box: `poetry--core--popper` (unless disabled) targets anchor | `community--astryx-component-tokenizer` actions hold on mousedown, press on click, reveal on focusin (if disabled_message?), conceal on focusout (if disabled_message?); targets box
- WIRING input: `community--astryx-component-tokenizer` actions command on command, typed on input, keydown on keydown, focused on focus; targets input
- WIRING more: `community--astryx-component-tokenizer` targets more
- WIRING end: `community--astryx-component-tokenizer` targets end
- WIRING clear: `community--astryx-component-tokenizer` actions clearAll on click; targets clear
- WIRING values: `community--astryx-component-tokenizer` targets values
- WIRING template: `community--astryx-component-tokenizer` targets template
- WIRING menu: `poetry--core--popper` (unless disabled) targets content | `community--astryx-component-tokenizer` targets menu
- WIRING list: `community--astryx-component-tokenizer` actions holdRow on mousedown, point on pointermove, pick on click; targets list
- WIRING empty: `community--astryx-component-tokenizer` targets empty
- WIRING create: `community--astryx-component-tokenizer` targets create
- BEHAVIOR popper (on root) - Positions the panel against its anchor and keeps it inside the viewport.
- RULE: items: is the whole source: [{ id:, label:, description:, icon:, keywords:, color: }]; the browser filters it, so render fewer items from the server for a large list. color: is a token colour; most sets keep the default.
- RULE: value: is an array of chosen ids (or { id:, label:, color: } hashes for values outside items:); name: posts them as name[] after a blank name[], so an empty choice posts [""].
- RULE: A host's script sets the value by writing data-community--astryx-component-tokenizer-value-value (a JSON array of ids or { id, label, color }) or a button's command "--value" (commandfor the id:); neither dispatches.
- RULE: Listen for community--astryx-component-tokenizer:change (detail { value, change: { type, item, query } }) to act on a change; type is add, create or remove.
- RULE: Put an action button in with_end_content; use max_entries: rather than refusing values on the server.
