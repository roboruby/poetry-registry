# community_magicui_file_tree - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_file_tree (`magicui_file_tree`)

Class: Community::MagicuiFileTree::Component - BEM block `community-magicui_file_tree`.
- `close_icon:` (string) - default "folder" - The lucide icon of a closed folder.
- `dir:` (symbol) - one of ltr|rtl, default "ltr" - The writing direction, ltr or rtl.
- `elements:` (any) - required - The tree: hashes with id:, name:, type:, selectable: and children:.
- `file_icon:` (string) - default "file" - The lucide icon of a file.
- `indicator:` (boolean) - default true - Draws the guide line down each open folder.
- `initial_expanded_items:` (any) - default [] - The ids of the folders open at first.
- `initial_selected_id:` (string) - The id selected at first; its folders render open.
- `open_icon:` (string) - default "folder-open" - The lucide icon of an open folder.
- `sort:` (symbol) - one of default|none, default "default" - default puts folders first, then names in natural order; none keeps the given order.
Slots: collapse_button (The original's CollapseButton: a ghost button in the tree's bottom corner that closes every open folder, or, when none is open, opens every folder that can open. The block is its visible label (an icon by default); expand_all: true renders every folder open.; with_collapse_button yields NOTHING to the block - no |param|, write content directly; with_collapse_button keywords: expand_all: ONLY).
- PART `magicui-file-tree` - The tree root, which owns the selection
- PART `magicui-file-tree-folder` - One folder: a Collapsible holding its row and its children | states: data-open (the folder is open)
- PART `magicui-file-tree-file` - One file row | states: data-selected (the row is selected (folder rows too))
- PART `magicui-file-tree-indicator` - The guide line down an open folder
- PART `magicui-file-tree-collapse-button` - The button that closes every open folder, or opens them all
- WIRING root: `community--magicui-file-tree` registers; actions select on click, travel on keydown
- WIRING collapse_button: `community--magicui-file-tree` actions toggleAll on click
- RULE: elements: is a list of hashes: id:, name:, type: ("file" or "folder", else a folder is what has children:), selectable: (false disables the row) and children:.
- RULE: initial_selected_id: selects a row and opens its folders; initial_expanded_items: opens folders by id.
- RULE: Selection is client state: listen for community--magicui-file-tree:select (detail.value is the id).
- RULE: with_collapse_button { label } adds the toggle that closes every open folder, or opens them all when none is open; with_collapse_button(expand_all: true) renders every folder open.
