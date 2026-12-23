# community_astryx_component_typeahead - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_typeahead (`astryx_component_typeahead`)

Class: Community::AstryxComponentTypeahead::Component - BEM block `community-astryx_component_typeahead`.
- `autofocus:` (boolean) - default false - Focuses the input when the page loads.
- `clear:` (boolean) - default true - Shows the clear button while an item is chosen.
- `description:` (string) - Help text under the label, above the field.
- `disabled:` (boolean) - default false - Dims the field, which keeps its tab stop, reads only and opens nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the field and the input's description.
- `empty_text:` (string) - What the menu says when nothing matches ("No results found").
- `entries_on_focus:` (boolean) - default false - Opens the menu on focus, before anything is typed.
- `id:` (string) - required - The input's DOM id: the label's for, and the start of every other id the typeahead renders.
- `items:` (any) - default [] - The source: hashes of id:, label: and optionally description:, icon: (a Lucide name), start: (rendered HTML), group:, keywords: and disabled:.
- `label:` (string) - required - The field's label, always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:).
- `max_menu_items:` (integer) - default 10 - The most rows the menu shows.
- `min_query_length:` (integer) - default 1 - The shortest query that opens the menu.
- `name:` (string) - The form param the chosen item's id posts under, from a hidden field.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - The input's placeholder while nothing is chosen.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the input.
- `size:` (symbol) - one of sm|md|lg, default "md" - The field's height: sm 28px, md 32px, lg 36px; the menu's rows follow.
- `start_icon:` (symbol) - format: icon-name - An icon at the field's start, by its Lucide name.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the field's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `value:` (string) - The chosen item's id; nothing is chosen without it.
- PART `astryx-component-typeahead` - The control: the field box, the hidden value and the menu, inside the field's column | states: data-size=sm|md|lg (always - the field's height); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-has-value (an item is chosen (the controller flips it)); data-editing (the chosen item's label is back in the input for editing (the controller sets it))
- PART `astryx-component-typeahead-box` - The bordered field holding the start icon, the input, the token and the end controls
- PART `astryx-component-typeahead-start` - The start icon
- PART `astryx-component-typeahead-lane` - The input's lane, the token painted over it
- PART `astryx-component-typeahead-input` - The text input, role=combobox
- PART `astryx-component-typeahead-end` - The clear button and the status glyph
- PART `astryx-component-typeahead-clear` - The clear button, shown while an item is chosen
- PART `astryx-component-typeahead-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-typeahead-value` - The hidden field posting the chosen item's id under name:
- PART `astryx-component-typeahead-value-name` - The chosen label, read after the field's label as the token's name
- PART `astryx-component-typeahead-menu` - The popup, a manual popover placed under the field | states: data-open (the menu is open); data-closed (the menu is shut); data-empty (nothing matches)
- PART `astryx-component-typeahead-list` - The listbox
- PART `astryx-component-typeahead-empty` - The no-matches message, an option that cannot be chosen
- PART `astryx-component-typeahead-group` - A group of rows under a heading, hidden while none of its rows match
- PART `astryx-component-typeahead-heading` - A group's heading
- PART `autocomplete-item` - One row, role=option: Poetry's autocomplete finds its rows by this slot | states: data-value (always - the item's id); data-label (always - the text the filter matches); data-highlighted (the keyboard or pointer highlight); data-selected (the chosen item (aria-selected rides along)); data-disabled (disabled: - never highlighted or chosen)
- PART `astryx-component-typeahead-item` - A row's content: the start, then the label over the description
- PART `astryx-component-typeahead-check` - The chosen row's trailing check
- PART `astryx-component-typeahead-live` - The polite live region that says a cleared value
- PART `astryx-component-typeahead-glyph-template` - With live_status: the status glyph of one status, which the field's controller stamps in the glyph's place | states: data-status=error|warning|success (always - the status it holds); data-plain (the tooltip variant's glyph for a status with no message)
- WIRING root: `poetry--core--autocomplete` (unless disabled) registers; values open_on_focus | `poetry--core--popper` (unless disabled) registers; values side, align, side_offset | `community--astryx-component-typeahead` registers; values max_menu_items, min_query_length, entries_on_focus, clearable, disabled, cleared_text; actions committed on poetry:autocomplete:commit, opened on poetry:autocomplete:open, closed on poetry:autocomplete:closed, typed on input, keydown on keydown, left on focusout | `community--astryx-component-field` targets edge (if live_status)
- WIRING status: `community--astryx-component-field` targets glyph (if live_status)
- WIRING glyph_template: `community--astryx-component-field` targets glyphTemplate
- WIRING box: `poetry--core--popper` (unless disabled) targets anchor | `community--astryx-component-typeahead` actions press on click, reveal on focusin (if disabled_message?), conceal on focusout (if disabled_message?); targets box
- WIRING input: `poetry--core--autocomplete` (unless disabled) actions input on input, focus on focus, blurred on focusout, keydown on keydown; targets input | `community--astryx-component-typeahead` targets input
- WIRING value_name: `community--astryx-component-typeahead` targets valueName
- WIRING clear: `community--astryx-component-typeahead` actions hold on pointerdown, clear on click; targets clear
- WIRING value: `community--astryx-component-typeahead` targets value
- WIRING menu: `poetry--core--autocomplete` (unless disabled) targets content | `poetry--core--popper` (unless disabled) targets content | `community--astryx-component-typeahead` targets menu
- WIRING list: `poetry--core--autocomplete` (unless disabled) targets list | `community--astryx-component-typeahead` targets list
- WIRING empty: `poetry--core--autocomplete` (unless disabled) targets empty | `community--astryx-component-typeahead` targets empty
- WIRING option: `poetry--core--autocomplete` (unless disabled) actions itemPress on pointerdown, itemEnter on pointerenter
- WIRING live: `community--astryx-component-typeahead` targets live
- BEHAVIOR popper (on root) - Positions the panel against its anchor and keeps it inside the viewport.
- RULE: items: is the whole source: [{ id:, label:, description:, icon:, start:, group:, keywords:, disabled: }]; the browser filters it, so render fewer items from the server for a large list.
- RULE: value: is the chosen item's id, and name: posts it from a hidden field; the typed text is never the value.
- RULE: Listen for community--astryx-component-typeahead:change (detail { value, label }) to act on a choice.
- RULE: start: takes rendered HTML for a row's start (an avatar with its tooltip off); icon: takes a Lucide name.
