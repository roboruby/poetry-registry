# community_kibo_ui_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_list (`kibo_ui_list`)

Class: Community::KiboUiList::Component - BEM block `community-kibo_ui_list`.
- `data:` (any) - The rows: { id:, name:, group: } hashes, group: naming a group's id, in order; any other keys ride along to the item block. A row whose group: names no group is not shown.
- `group_class:` (string) - Classes for each group's panel.
- `groups:` (any) - The groups, top to bottom: { id:, name:, color: } hashes, with any other keys the header block reads.
- `item_class:` (string) - Classes for each row.
- `label:` (string) - The list's accessible name; "List" when blank.
Slots: header (A group's header content, drawn from the group's hash (the block takes it). Without it the group's dot and name show.; with_header yields NOTHING to the block - no |param|, write content directly), item (A row's content, drawn from the item's hash (the block takes it). Without it the item's name shows in medium type.; with_item yields NOTHING to the block - no |param|, write content directly).
- PART `kibo-ui-list` - The list: a named region | states: data-dragging (a row is lifted)
- PART `kibo-ui-list-group` - One group: its header over its rows, the drop target | states: data-over (the lifted row overlaps this group most) | vars: --kibo-ui-list-color (the group's colour, from its color: class)
- PART `kibo-ui-list-header` - The group's header band
- PART `kibo-ui-list-dot` - The header's coloured dot
- PART `kibo-ui-list-title` - The group's name in the default header
- PART `kibo-ui-list-items` - The group's rows
- PART `kibo-ui-list-item` - One row: focusable, the element a drag starts on | states: data-dragging (the row the pointer carries); data-lifted (the row lifted by the keyboard)
- PART `kibo-ui-list-name` - A row's name when no item block is given
- PART `kibo-ui-list-instructions` - The hidden keyboard instructions every row is described by
- WIRING root: `community--kibo-ui-list` registers; values picked_message, over_message, moved_message, dropped_message, cancelled_message
- WIRING group: `community--kibo-ui-list` targets group
- WIRING items: `community--kibo-ui-list` targets list
- WIRING item: `community--kibo-ui-list` actions key on keydown; targets item
- RULE: groups: is a list of { id:, name:, color: } hashes and data: a list of { id:, name:, group: } hashes, group: naming a group's id; any other keys ride along to the blocks. Ids are unique.
- RULE: A group's color: is a class that sets --kibo-ui-list-color, such as [--kibo-ui-list-color:#10B981]; read it in a row with bg-[var(--kibo-ui-list-color)] so the dot follows the row into another group.
- RULE: with_header { |group| } draws a group's header and with_item { |item| } a row's content, from the hashes as given; without them the group's dot and name and the row's name show.
- RULE: Listen for community--kibo-ui-list:change (detail { data }, every row as { id, group } in order) to keep a move; it posts nothing.
