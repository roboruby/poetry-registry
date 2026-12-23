# community_astryx_component_tree_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_tree_list (`astryx_component_tree_list`)

Class: Community::AstryxComponentTreeList::Component - BEM block `community-astryx_component_tree_list`.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - The rows' block padding: compact 4px, balanced 8px, spacious 12px.
- `header:` (string) - Body text above the tree, which names it.
- `items:` (any) - default [] - The rows: hashes of id:, label:, description:, start_content:, end_content:, children:, expanded:, selected:, disabled:, href:, target: and button:.
- `label:` (string) - The tree's aria-label when it has no header.
- `variant:` (symbol) - one of line_guides|no_guides, default "line_guides" - line_guides draws a guide down each open group; no_guides keeps the indent alone.
Slots: heading (Rich content above the tree in place of header: (a heading, a label with an icon); it names the tree.).
- PART `astryx-component-tree-list` - The wrapper: the header above the tree | states: data-density=compact|balanced|spacious (always); data-variant=line-guides|no-guides (always); data-expandable (set when a row has children: a row without them keeps the chevron's column)
- PART `astryx-component-tree-list-header` - The header, which the tree's aria-labelledby names
- PART `astryx-component-tree-list-tree` - The <ul role=tree>, the one Tab stop's keys and clicks
- PART `astryx-component-tree-list-item` - A row's <li role=treeitem>: aria-level, posinset, setsize, expanded, selected and disabled | states: data-tree-id (always - the row's id: in the controller's events)
- PART `astryx-component-tree-list-row-wrapper` - Holds the row with half the row gap above and below; its guide when it is a group's last row
- PART `astryx-component-tree-list-row` - The painted row: its fill, its press and its focus ring | states: data-interactive (a link, a button or a row with children: the pointer and the hover tint); data-selected (selected: true, the accent tint); data-disabled (disabled: true, at half strength); data-leaf (a row without children)
- PART `astryx-component-tree-list-content` - The row's content, indented for its level
- PART `astryx-component-tree-list-chevron` - The chevron button of a row with children, tabindex -1
- PART `astryx-component-tree-list-start` - The start content
- PART `astryx-component-tree-list-action` - The label and description: a link with href:, a button with button: true, else a span
- PART `astryx-component-tree-list-label` - The label, which names the row
- PART `astryx-component-tree-list-description` - The description, which describes the row
- PART `astryx-component-tree-list-end` - The end content, at the row's end
- PART `astryx-component-tree-list-group` - A row's children, <ul role=group>, hidden while the row is shut
- WIRING root: `community--astryx-component-tree-list` registers; actions morphed on turbo:morph-element
- WIRING tree: `community--astryx-component-tree-list` actions keydown on keydown, focused on focusin, press on click, auxpress on auxclick; targets tree
- RULE: Give the tree items: as data, a list of hashes with id: and label:, nesting rows under children:.
- RULE: Name the tree with header: (visible) or label: (aria-label).
- RULE: A row's action is href: (a link) or button: true (the activate event); a row with children and neither opens and shuts.
- RULE: Seed what is open with expanded: true and the current row with selected: true; the controller keeps what a person opens.
- RULE: start_content: and end_content: take markup: poetry_icon(..., class: "astryx-component-icon-sm"), a poetry_badge.
