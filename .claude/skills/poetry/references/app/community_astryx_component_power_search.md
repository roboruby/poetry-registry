# community_astryx_component_power_search - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_power_search (`astryx_component_power_search`)

Class: Community::AstryxComponentPowerSearch::Component - BEM block `community-astryx_component_power_search`.
- `autofocus:` (boolean) - default false - Focuses the input when the page loads.
- `clear:` (boolean) - default true - Shows a Clear all button at the field's end while a filter shows.
- `config:` (any) - required - { name:, fields: [...], content_search_field_key: }: each field a hash of key:, label: and operators: (key:, label: or i18n_key:, value: { type:, ... }), and optionally icon:, description:, group:, default_operator:, typeahead_aliases: and typeahead_min_query_length:.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stop, posts nothing and opens nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the field and the input's description.
- `filters:` (any) - default [] - The filters at load: hashes of field:, operator:, value: { type:, value: } and read_only:.
- `id:` (string) - required - The input's DOM id: the label's for, and the start of every other id the search renders.
- `label:` (string) - The field's label ("Search"), hidden unless label_hidden: false.
- `label_hidden:` (boolean) - default true - Keeps the label and the description for assistive technology only.
- `loading:` (boolean) - default false - Shows a spinner named Loading at the field's end and marks the input busy.
- `max_search_results:` (integer) - default 10 - The most rows the list shows for a typed query.
- `max_token_length:` (integer) - default 40 - The longest token text before its value is cut.
- `name:` (string) - The form param the filters post under, as one JSON array.
- `placeholder:` (string) - The input's placeholder while no filter shows ("Search…").
- `read_only:` (boolean) - default false - Shows the filters with no remove, edit or Clear all, and opens nothing.
- `result_count:` (any) - How many results the filters match: a number reads "12 results", a string shows as is. A page's script changes it with the control's result-count value or "--result-count".
- `size:` (symbol) - one of sm|md|lg, default "md" - The field's height: sm 28px, md 32px, lg 36px; the tokens follow.
- `start_icon:` (symbol) - format: icon-name - An icon at the field's start, by its Lucide name.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
Slots: end_content (Content at the field's end, after the result count and before Clear all.).
- PART `astryx-component-power-search` - The control: the field box, the posted field, the list and the editor, inside the field's column | states: data-size=sm|md|lg (always - the field's height); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-read-only (set when read_only: is); data-has-value (a token shows (the controller flips it)); data-focused (focus is inside the field (the controller sets it)); data-open (the list is open); data-editing (the editor is open)
- PART `astryx-component-power-search-box` - The bordered field, role=group named by the label: the start icon, the tokens, the input and the end lane
- PART `astryx-component-power-search-start` - The start icon
- PART `astryx-component-power-search-token-text` - A token's visible text: its label, then its value in bold
- PART `astryx-component-power-search-token-label` - "Field: operator"
- PART `astryx-component-power-search-token-value` - The value, in bold
- PART `astryx-component-power-search-input` - The text input, role=combobox
- PART `astryx-component-power-search-end` - The end lane at the first row's end: the spinner, the result count, the end content, Clear all and the status glyph
- PART `astryx-component-power-search-count` - The result count, said politely when it changes; hidden while there is none
- PART `astryx-component-power-search-end-content` - The host's end content
- PART `astryx-component-power-search-clear` - The Clear all button, shown while a token shows
- PART `astryx-component-power-search-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-power-search-value` - The hidden field posting the filters as JSON
- PART `astryx-component-power-search-templates` - The <template>s the browser copies: a token, a list row, the row icons and every editor control
- PART `astryx-component-power-search-menu` - The popup, a manual popover placed under the field | states: data-open (the list is open); data-closed (the list is shut)
- PART `astryx-component-power-search-list` - The listbox, named Search results
- PART `astryx-component-power-search-empty` - The no-matches message, an option that cannot be chosen
- PART `astryx-component-power-search-option` - One row, role=option | states: data-highlighted (the keyboard or pointer highlight)
- PART `astryx-component-power-search-item` - A row's content: the icon, then the label over the description
- PART `astryx-component-power-search-editor` - The editor: Poetry's popover, anchored to the whole field
- PART `astryx-component-power-search-editor-frame` - The editor's panel content: the row and the footer
- PART `astryx-component-power-search-editor-row` - The Field, Operator and value cells, side by side, stacked in a panel under 400px
- PART `astryx-component-power-search-cell` - One cell of the row | states: data-cell=field|operator|value (always)
- PART `astryx-component-power-search-editor-footer` - Delete at the start; Cancel and Apply at the end
- WIRING root: `poetry--core--popper` (unless inert?) registers; values side, align, side_offset | `community--astryx-component-power-search` registers; values config, filters, disabled, max_search_results, max_token_length, placeholder, words; actions entered on focusin, left on focusout, removed on community--astryx-component-token:remove, editorClosed on poetry:popover:closed, morphed on turbo:morph-element
- WIRING box: `poetry--core--popper` (unless inert?) targets anchor | `community--astryx-component-power-search` actions hold on mousedown, press on click, reveal on focusin (if disabled_message?), conceal on focusout (if disabled_message?); targets box
- WIRING input: `community--astryx-component-power-search` actions command on command, typed on input, keydown on keydown, focused on focus; targets input
- WIRING token: `community--astryx-component-power-search` actions edit on click
- WIRING end: `community--astryx-component-power-search` targets end
- WIRING count: `community--astryx-component-power-search` targets count
- WIRING clear: `community--astryx-component-power-search` actions clearAll on click; targets clear
- WIRING value: `community--astryx-component-power-search` targets value
- WIRING templates: `community--astryx-component-power-search` targets templates
- WIRING editor: `community--astryx-component-power-search` targets editor
- WIRING menu: `poetry--core--popper` (unless inert?) targets content | `community--astryx-component-power-search` targets menu
- WIRING list: `community--astryx-component-power-search` actions holdRow on mousedown, point on pointermove, pick on click; targets list
- WIRING empty: `community--astryx-component-power-search` targets empty
- BEHAVIOR popper (on root) - Positions the panel against its anchor and keeps it inside the viewport.
- RULE: config: { fields: [{ key:, label:, operators: [{ key:, label: | i18n_key:, value: { type:, ... } }] }] } describes every field; the browser filters it, so keep it to the fields a person can filter by.
- RULE: filters: and the posted JSON share one shape: [{ field:, operator:, value: { type:, value: | unixSeconds: }, isReadOnly: }]; parse params[name] with JSON.parse on the server.
- RULE: Listen for community--astryx-component-power-search:change (detail { filters, changeType, index }) to refresh results; pass result_count: so the field says how many matched, and after a change in the browser write data-community--astryx-component-power-search-result-count-value on the control.
- RULE: To set the filters from the page, write the posted JSON to data-community--astryx-component-power-search-value-value, or press a button with command: "--value" and commandfor: the id:; no change event follows.
- RULE: custom and nested value types are not supported: raise them as separate controls.
