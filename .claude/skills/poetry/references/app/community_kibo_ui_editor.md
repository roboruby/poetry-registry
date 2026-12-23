# community_kibo_ui_editor - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_editor (`kibo_ui_editor`)

Class: Community::KiboUiEditor::Component - BEM block `community-kibo_ui_editor`.
- `editable:` (boolean) - default true - false shows the document read-only.
- `id:` (string) - The root's DOM id, and the start of its parts' ids.
- `label:` (string) - The editable area's accessible name ("Editor" by default).
- `library:` (string) - default "https://esm.sh/%{package}@%{version}?deps=@tiptap/core@3.35.2,@tiptap/pm@3.35.2,@tiptap/starter-kit@3.35.2,@tiptap/extension-blockquote@3.35.2,@tiptap/extension-bold@3.35.2,@tiptap/extension-bubble-menu@3.35.2,@tiptap/extension-code@3.35.2,@tiptap/extension-code-block@3.35.2,@tiptap/extension-code-block-lowlight@3.35.2,@tiptap/extension-document@3.35.2,@tiptap/extension-floating-menu@3.35.2,@tiptap/extension-hard-break@3.35.2,@tiptap/extension-heading@3.35.2,@tiptap/extension-horizontal-rule@3.35.2,@tiptap/extension-italic@3.35.2,@tiptap/extension-link@3.35.2,@tiptap/extension-list@3.35.2,@tiptap/extension-paragraph@3.35.2,@tiptap/extension-strike@3.35.2,@tiptap/extension-subscript@3.35.2,@tiptap/extension-superscript@3.35.2,@tiptap/extension-table@3.35.2,@tiptap/extension-text@3.35.2,@tiptap/extension-text-style@3.35.2,@tiptap/extension-typography@3.35.2,@tiptap/extension-underline@3.35.2,@tiptap/extensions@3.35.2,@tiptap/suggestion@3.35.2,prosemirror-model@1.25.13,prosemirror-transform@1.13.0,prosemirror-state@1.4.4,prosemirror-view@1.44.3,prosemirror-commands@1.7.2,prosemirror-keymap@1.2.3,prosemirror-history@1.5.3,prosemirror-schema-list@1.6.1,prosemirror-dropcursor@1.8.4,prosemirror-gapcursor@1.4.1,prosemirror-tables@1.8.5,@floating-ui/dom@1.8.0,linkifyjs@4.4.0,highlight.js@11.11.1,lowlight@3.3.0" - Where the engine loads from: an address with %{package} for each package's name and %{version} for its version; "%{package}" loads the bare names a host pins.
- `limit:` (integer) - The most characters the document may hold; typing past it is refused.
- `name:` (string) - The form param the document posts under, from a hidden field.
- `placeholder:` (string) - Shown while the document is empty.
- `post_as:` (symbol) - one of json|html, default "json" - json or html: what the hidden field holds.
- `value:` (any) - The document at load: the editor's JSON (a Hash, or a String holding it) or HTML. Blank is empty.
Slots: floating_menu (The menu beside the caret on an empty line: nodes: the block types it sets, icons only (heading_1, bullet_list, quote, code, table by default).; with_floating_menu keywords: nodes: ONLY), bubble_menu (The menu over a selection: nodes: the Text selector's block types, formats: the Format selector's marks, link: (true) and clear_formatting: (true).; with_bubble_menu keywords: nodes:, formats:, link:, clear_formatting: ONLY), count (The count pill at the bottom right: kind: :words or :characters; the block is its label.; with_count yields NOTHING to the block - no |param|, write content directly; with_count keywords: kind: ONLY).
- PART `kibo-ui-editor` - The root: the document, the menus, the count and the hidden field | states: data-ready (the engine is mounted (the controller sets it))
- PART `kibo-ui-editor-content` - The wrapper the menus are placed in
- PART `kibo-ui-editor-document` - The editable document, role=textbox
- PART `kibo-ui-editor-floating-menu` - The floating menu's buttons
- PART `kibo-ui-editor-bubble-menu` - The bubble menu: the selectors, the link and clear formatting
- PART `kibo-ui-editor-slash-menu` - The slash command menu, a Command list
- PART `kibo-ui-editor-link-form` - The link popover's field and buttons
- PART `kibo-ui-editor-count` - The count pill
- PART `kibo-ui-editor-count-value` - The number in the count pill
- PART `kibo-ui-editor-value` - The hidden field holding the document
- WIRING root: `community--kibo-ui-editor` registers; values library, content (if json_content), placeholder, limit (if limit), classes, post_as, count_kind, editable
- WIRING document: `community--kibo-ui-editor` targets document
- WIRING floating_menu: `community--kibo-ui-editor` targets floating
- WIRING bubble_menu: `community--kibo-ui-editor` targets bubble
- WIRING slash_menu: `community--kibo-ui-editor` targets slash
- WIRING count_value: `community--kibo-ui-editor` targets count
- WIRING value: `community--kibo-ui-editor` targets value
- RULE: value: is the editor's JSON document (a Hash) or HTML; name: posts it from a hidden field (post_as: :json or :html).
- RULE: with_floating_menu, with_bubble_menu and with_count(kind: :words) { "Words: " } add the parts; the slash menu is always on.
- RULE: Render stored content read-only with Community::KiboUiEditor::Document.new(value).to_html.
