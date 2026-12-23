# community_astryx_component_richtext_rich_text_editor - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_richtext_rich_text_editor (`astryx_component_richtext_rich_text_editor`)

Class: Community::AstryxComponentRichtextRichTextEditor::Component - BEM block `community-astryx_component_richtext_rich_text_editor`.
- `auto_link:` (boolean) - default false - Turns typed or pasted web addresses and email addresses into links that open in a new tab.
- `autofocus:` (boolean) - default false - Focuses the editor once it is ready.
- `description:` (string) - Help text under the label, above the editor.
- `disabled:` (boolean) - default false - Dims the field, takes it out of the tab order, makes its links inert and posts nothing.
- `id:` (string) - The editable surface's DOM id, and the start of every other id the field renders.
- `label:` (string) - required - The field's label, always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `library:` (string) - default "https://cdn.jsdelivr.net/npm/%{package}@0.52.0/+esm" - Where Lexical loads from, with %{package} for each package's name; "%{package}" loads the bare names a host pins in its importmap.
- `max_length:` (integer) - Shows a "count/max" counter under the field, in the error colour past the limit; typing is not stopped.
- `min_height:` (any) - default "4.5rem" - The writing area's minimum height: pixels or a CSS length.
- `name:` (string) - The form param the document's JSON posts under, from a hidden field; absent while disabled.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - Shown while the document is one empty paragraph.
- `read_only:` (boolean) - default false - Shows the document at full strength, in the tab order and announced read-only; nothing edits it.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required.
- `size:` (symbol) - one of sm|md|lg, default "md" - sm, md or lg: lg adds 4px above and below the text.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the edge colour and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip, default "attached" - attached tucks the message under the field with a glyph inside it; detached floats it below; tooltip shows only the glyph, a button that shows the message.
- `tab_escape_hint:` (string) - The hidden hint about Escape then Tab; "" leaves it out.
- `value:` (any) - The document at load: Lexical's serialized editor state, as a JSON String or a Hash. Blank is empty.
- `width:` (any) - The field's width: a number of pixels or a CSS length ("32rem"); never wider than its container.
Slots: toolbar (The formatting toolbar along the top: label: ("Text formatting"), heading_levels: (h1, h2, h3), size: (:sm, :md, :lg; sm), link: (true) and new_tab_links: (true); the block is controls after the built-in ones.; with_toolbar yields NOTHING to the block - no |param|, write content directly; with_toolbar keywords: label:, heading_levels:, size:, link:, new_tab_links: ONLY).
- PART `astryx-component-richtext-rich-text-editor` - The root: the field, the hidden value and the hint | states: data-size=sm|md|lg (always - the size); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-readonly (set when read_only: is); data-ready (Lexical is mounted (the controller sets it)); data-astryx-component-richtext-rich-text-editor-sizing (set with width: or min_height: - the name its <style> block is scoped to)
- PART `astryx-component-richtext-rich-text-editor-box` - The bordered surface: the toolbar, the writing area and the status glyph | states: data-size=sm|md|lg (always - the size)
- PART `astryx-component-richtext-rich-text-editor-body` - The writing area's padding round the document and the placeholder
- PART `astryx-component-richtext-rich-text-editor-content` - The editable document, role=textbox
- PART `astryx-component-richtext-rich-text-editor-placeholder` - The placeholder over an empty document
- PART `astryx-component-richtext-rich-text-editor-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-richtext-rich-text-editor-counter` - The count under the field with max_length: | states: data-over (the count is past max_length (the controller flips it))
- PART `astryx-component-richtext-rich-text-editor-count` - The visible count/max
- PART `astryx-component-richtext-rich-text-editor-counter-live` - The polite region saying what is left, from 80% of the limit
- PART `astryx-component-richtext-rich-text-editor-value` - The hidden field holding the document's JSON
- PART `astryx-component-richtext-rich-text-editor-hint` - The hidden hint about Escape then Tab
- PART `astryx-component-richtext-rich-text-editor-actions` - The toolbar's controls, role=group, scrolling sideways when tight
- PART `astryx-component-richtext-rich-text-editor-block` - The block format selector's slot
- PART `astryx-component-richtext-rich-text-editor-link-form` - The link popover's row: the address field and its buttons
- PART `astryx-component-richtext-rich-text-editor-link-field` - The link popover's address field and its error
- PART `astryx-component-richtext-rich-text-editor-link-error` - The link popover's error, hidden until an address is refused
- WIRING root: `community--astryx-component-richtext-rich-text-editor` registers; values theme, library, editable, disabled, auto_link, autofocus, new_tab_links, max_length (if max_length), words
- WIRING content: `community--astryx-component-richtext-rich-text-editor` targets content
- WIRING placeholder: `community--astryx-component-richtext-rich-text-editor` targets placeholder
- WIRING value: `community--astryx-component-richtext-rich-text-editor` targets value
- WIRING count: `community--astryx-component-richtext-rich-text-editor` targets count
- WIRING counter: `community--astryx-component-richtext-rich-text-editor` targets counter
- WIRING counter_live: `community--astryx-component-richtext-rich-text-editor` targets live
- RULE: value: is the Lexical editor state JSON (a String or a Hash); name: posts the edited JSON from a hidden field.
- RULE: Render stored content elsewhere with Community::AstryxComponentRichtextRichTextEditor::Document.new(json).to_html inside an element with the class Document::SCOPE.
- RULE: with_toolbar adds the formatting toolbar; its block is extra controls after the built-in ones.
