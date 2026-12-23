# community_assistant_ui_elements_file_tree - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_file_tree (`assistant_ui_elements_file_tree`)

Class: Community::AssistantUiElementsFileTree::Component - BEM block `community-assistant_ui_elements_file_tree`.
- `nodes:` (any) - default [] - Tree rows as {path:, name:, depth:, kind:, additions:, deletions:}.
- `total_additions:` (integer) - default 0 - The added-lines total in the header.
- `total_deletions:` (integer) - default 0 - The removed-lines total in the header.
- `visible_count:` (integer) - default 0 - How many nodes show, from the first.
- PART `assistant-ui-elements-file-tree` - The card
- PART `assistant-ui-elements-file-tree-header` - Count and totals
- PART `assistant-ui-elements-file-tree-count` - The files-changed label
- PART `assistant-ui-elements-file-tree-totals` - The +/- totals
- PART `assistant-ui-elements-file-tree-row` - One node | states: data-kind=folder|file (the node's kind)
- PART `assistant-ui-elements-file-tree-name` - The node's name
- PART `assistant-ui-elements-file-tree-counts` - A file's +/- counts
- RULE: nodes: is a list of {path:, name:, depth:, kind: 'folder' | 'file', additions:, deletions:}; visible_count: limits how many render; the header counts every file node.
