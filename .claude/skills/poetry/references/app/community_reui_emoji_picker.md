# community_reui_emoji_picker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_emoji_picker (`reui_emoji_picker`)

Class: Community::ReuiEmojiPicker::Component - BEM block `community-reui_emoji_picker`.
- `close_on_select:` (boolean) - default true - A pick closes the popover (Shift keeps it open).
- `columns:` (any) - default 8 - Cells per row, 4 to 12, or :auto to fill the panel.
- `controlled:` (boolean) - default false - A pick dispatches change and leaves the value to the host (the original's value= with onValueChange); with no value: the trigger keeps its icon.
- `custom_categories:` (any) - default [] - Tabs for custom emoji: [{ id:, label:, icon: (a Lucide name) or src: (an image) }].
- `custom_emojis:` (any) - default [] - Image emoji: [{ id:, label:, src:, shortcodes:, tags:, category: }].
- `data_url:` (string) - default "https://cdn.jsdelivr.net/npm/emojibase-data@17.0.0" - Base address of an emojibase-data copy (the pinned CDN release).
- `default_skin_tone:` (integer) - default 0 - The skin tone before a person picks one: 0 (default) to 5 (dark).
- `disabled:` (boolean) - default false - Disables the trigger and the panel.
- `emoji_version:` (any) - default "auto" - Hides emoji newer than this Emoji version; "auto" hides what the device cannot draw.
- `form:` (string) - The id of the form the hidden input belongs to, when outside it.
- `insert_into:` (string) - The id of a text field each pick is inserted into at its caret; focus returns to it when the popover closes.
- `invalid:` (boolean) - default false - Marks the trigger aria-invalid.
- `label:` (string) - Names the trigger, the popup and an inline panel ("Add emoji", "Emoji picker").
- `locale:` (string) - default "en" - An emojibase locale: names, keywords and category names in it.
- `name:` (string) - The form parameter a hidden input submits the value as.
- `recent:` (any) - default [] - A recent list to start from: [{ id: hexcode, count: }].
- `recent_limit:` (integer) - How many recent emoji show; two rows by default, 0 hides the section.
- `recent_mode:` (symbol) - one of frequent|recent, default "frequent" - frequent orders recent emoji by use count, recent by last use.
- `recent_storage_key:` (any) - default "reui-emoji-picker-recent" - localStorage key of the recent list; nil keeps it for the page only.
- `required:` (boolean) - default false - A form will not submit without a value.
- `sections:` (any) - The sections in order: "recent", custom category ids and category keys. All by default.
- `shortcodes:` (any) - default ["github"] - Shortcode sets searched and shown (github, iamcal, emojibase, cldr); false fetches none.
- `size:` (symbol) - one of sm|default|lg, default "default" - sm, default or lg: 16, 20 or 26px glyphs in 26, 30 or 38px cells.
- `skin_tone_storage_key:` (any) - default "reui-emoji-picker-skin-tone" - localStorage key of the skin tone; nil keeps it for the page only.
- `value:` (string) - The picked emoji: a native emoji, or :shortcode: for a custom one.
- PART `reui-emoji-picker` - The root, display: contents: the parts, the trigger and the hidden field
- PART `reui-emoji-picker-panel` - picker.panel, or the popup's surface: the parts in a column | states: data-surface=inline|popup (always); data-size=sm|default|lg (always); data-columns (the cells per row, or auto); data-status=loading|ready|error (always); data-disabled (disabled: true)
- PART `reui-emoji-picker-header` - picker.header: the row above the grid
- PART `reui-emoji-picker-search` - picker.search: Poetry's input group, the grid's combobox
- PART `reui-emoji-picker-categories` - picker.categories: Poetry's tabs, one per section
- PART `reui-emoji-picker-list` - picker.list: the listbox of sections | states: data-keyboard (the keyboard moves the highlight); data-overflow-start (rows are scrolled out above); data-overflow-end (rows are scrolled out below)
- PART `reui-emoji-picker-loading` - The skeleton rows while the data loads
- PART `reui-emoji-picker-grid` - The sections the controller draws
- PART `reui-emoji-picker-empty` - The search's empty state
- PART `reui-emoji-picker-error` - The failed load, with Try again
- PART `reui-emoji-picker-status` - The live region announcing results and picks
- PART `reui-emoji-picker-section` - One section: its name and its cells
- PART `reui-emoji-picker-section-header` - A section's sticky name
- PART `reui-emoji-picker-rows` - A section's grid of cells
- PART `reui-emoji-picker-emoji` - One cell, a listbox option | states: data-active (highlighted); data-keyboard (highlighted by the keyboard); data-selected (the value)
- PART `reui-emoji-picker-glyph` - An emoji drawn in the emoji font
- PART `reui-emoji-picker-image` - A custom emoji's image
- PART `reui-emoji-picker-footer` - picker.footer: the row under the grid
- PART `reui-emoji-picker-preview` - picker.preview: the highlighted emoji, its name and shortcode
- PART `reui-emoji-picker-preview-emoji` - The preview of an emoji
- PART `reui-emoji-picker-preview-label` - The emoji's name
- PART `reui-emoji-picker-preview-code` - The emoji's first shortcode
- PART `reui-emoji-picker-preview-empty` - The preview while nothing is highlighted
- PART `reui-emoji-picker-skin-tone` - picker.skin_tone: Poetry's dropdown menu of six tones
- PART `reui-emoji-picker-value` - picker.emoji: a value drawn like the grid draws it | states: data-placeholder (no value)
- PART `reui-emoji-picker-value-placeholder` - What picker.emoji shows while there is no value
- PART `reui-emoji-picker-field` - The hidden input that submits the value, with name:
- WIRING root: `community--reui-emoji-picker` registers; values value, controlled, data_url, locale, shortcodes, emoji_version, categories, custom, custom_categories, recent_mode, recent_limit, recent, recent_key, skin_tone, tone_key, columns, close_on_select, insert_into, labels, disabled; actions command on command, opened on poetry:popover:open, closed on poetry:popover:closed, prefetch on pointerover/focusin, morphed on turbo:morph-element
- RULE: With no block reui_emoji_picker renders a trigger and its popover. With a block, write picker.trigger then picker.popup together, or picker.panel inline; inside them picker.header { picker.search }, picker.categories, picker.list and picker.footer { picker.preview + picker.skin_tone }.
- RULE: Listen for community--reui-emoji-picker:change (detail { value, emoji, skinTone }); value is the native emoji in its tone, or :shortcode: for a custom emoji.
- RULE: A picker that inserts and keeps no value of its own is controlled: true (with insert_into: a field id to insert at its caret); a form field gives name:.
- RULE: custom_emojis: [{ id:, label:, src:, shortcodes:, tags:, category: }] adds image emoji; custom_categories: [{ id:, label:, icon: or src: }] gives their tab; sections: orders the sections ("recent", custom ids, the nine category keys).
- RULE: Buttons command it: command: "--select" with value: an emoji picks it, "--clear" empties the value, "--random" with value: category keys picks one at random; commandfor: the picker's id.
