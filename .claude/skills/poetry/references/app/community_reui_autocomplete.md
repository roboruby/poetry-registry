# community_reui_autocomplete - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_autocomplete (`reui_autocomplete`)

Class: Community::ReuiAutocomplete::Component - BEM block `community-reui_autocomplete`.
- `auto_highlight:` (boolean) - default false - Highlights the first match while filtering, so Enter picks it.
- `content_class:` (string) - Classes for the popup, merged after its own ("pt-0").
- `disabled:` (boolean) - default false - Dims the input, which can be neither typed into nor opened.
- `empty_text:` (string) - What the list says when nothing matches ("No items found."); a status line says it instead when status: is on.
- `id:` (string) - The input's DOM id (a label's for= target); the root's, list's and rows' ids derive from it (-root, -list, -item-n).
- `items:` (any) - default [] - The rows: strings, { value:, label:, keywords:, disabled: } hashes, or { group:, items: [...] } hashes for rows under a group label. Rows from the block follow them.
- `label:` (string) - The input's accessible name, when no visible label names it.
- `list_class:` (string) - Classes for the scrolling list, merged after its own.
- `name:` (string) - The form param the input's text submits under, as typed or as picked.
- `param:` (string) - default "q" - The query parameter url: receives the typed text in.
- `placeholder:` (string) - Placeholder text shown while the input is empty.
- `show_clear:` (boolean) - default false - A button at the input's end that empties it, shown while it holds text.
- `show_trigger:` (boolean) - default false - A chevron button at the input's end that opens and closes the list; the clear button takes its place while the input holds text.
- `size:` (symbol) - one of sm|default|lg, default "default" - The input's height: sm 28px, default 32px, lg 36px.
- `status:` (any) - default false - A polite status line over the list: true for the English texts, or a Hash of idle: (shown while the input is empty), loading:, found: (a String or { one:, other: } with %{count}), none: (with %{query}) and error:.
- `url:` (string) - Where the rows come from for the typed text: the response renders reui_autocomplete with the matching rows, and they replace the list's.
- `value:` (string) - The input's starting text.
- PART `reui-autocomplete` - The field: the input with its buttons, and the popup it anchors | states: data-size=sm|default|lg (always - size:); data-disabled (disabled: is set)
- PART `reui-autocomplete-input` - The text input, role=combobox: the value itself | states: data-size=sm|default|lg (always - size:)
- PART `reui-autocomplete-trigger` - show_trigger: the chevron button that opens and closes the list, hidden while the clear button shows
- PART `reui-autocomplete-clear` - show_clear: the button that empties the input, hidden while it is empty
- PART `reui-autocomplete-content` - The popup, placed under the input by Poetry's popper | states: data-open (the list is open); data-closed (the list is closed); data-empty (no row matches)
- PART `reui-autocomplete-status` - status: the polite status line over the list
- PART `reui-autocomplete-loading` - With status:, the loading view the status line shows while url: rows load
- PART `reui-autocomplete-status-loading` - The loading view: a spinner and the loading text
- PART `reui-autocomplete-empty` - The no-matches message, hidden while anything matches
- PART `reui-autocomplete-list` - The listbox, which scrolls
- PART `reui-autocomplete-group` - autocomplete.group: rows under a label, hidden while none of them match
- PART `reui-autocomplete-group-label` - A group's label
- PART `autocomplete-item` - One row, role=option: Poetry's autocomplete finds its rows by this slot | states: data-value (always - what a pick writes into the input); data-label (always - the value and the keywords, which the typed text matches); data-highlighted (the keyboard or pointer highlight); data-disabled (disabled: - never highlighted or picked)
- WIRING root (unless disabled): `poetry--core--autocomplete` registers; values open_on_focus | `poetry--core--popper` registers; values side, align, side_offset | `community--reui-autocomplete` registers; values auto_highlight, url (if remote?), param (if remote?), idle_text (if status_line?), found_one_text (if status_line?), found_other_text (if status_line?), none_text (if status_line?), error_text (if status_line?); actions typed on input, opened on poetry:autocomplete:open, closed on poetry:autocomplete:closed, morphed on turbo:morph-element
- WIRING input (unless disabled): `poetry--core--autocomplete` actions input on input, focus on focus, blurred on focusout, keydown on keydown; targets input | `poetry--core--popper` targets anchor | `community--reui-autocomplete` targets input
- WIRING trigger (unless disabled): `community--reui-autocomplete` actions hold on mousedown, toggle on click; targets trigger
- WIRING clear (unless disabled): `community--reui-autocomplete` actions hold on mousedown, clear on click; targets clear
- WIRING content (unless disabled): `poetry--core--autocomplete` targets content | `poetry--core--popper` targets content | `community--reui-autocomplete` targets content
- WIRING status (unless disabled): `community--reui-autocomplete` targets status
- WIRING loading (unless disabled): `community--reui-autocomplete` targets loading
- WIRING empty (unless disabled): `poetry--core--autocomplete` targets empty | `community--reui-autocomplete` targets empty
- WIRING list (unless disabled): `poetry--core--autocomplete` targets list | `community--reui-autocomplete` targets list
- WIRING item (unless disabled): `poetry--core--autocomplete` actions itemPress on pointerdown, itemEnter on pointerenter
- BEHAVIOR popper (on root) - Positions the panel against its anchor and keeps it inside the viewport.
- RULE: The input IS the value: name: is the param key, free text submits as typed, and a picked row writes its value into the input. Listen for the input's own input event, or poetry:autocomplete:commit for a pick.
- RULE: Rows come from items: (strings, { value:, label:, keywords:, disabled: } hashes, or { group:, items: [...] } hashes) or from the block: autocomplete.item(value, keywords:) { markup } and autocomplete.group(label) { rows }.
- RULE: Give the input a name: label: when no visible label names it, or id: and a poetry_label(for_id:).
- RULE: url: loads the rows from the host for the typed text (param: names the parameter); its response renders reui_autocomplete with the matching rows. Pair it with status: for the loading and count line.
