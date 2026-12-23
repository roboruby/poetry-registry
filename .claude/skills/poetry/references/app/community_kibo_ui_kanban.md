# community_kibo_ui_kanban - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_kanban (`kibo_ui_kanban`)

Class: Community::KiboUiKanban::Component - BEM block `community-kibo_ui_kanban`.
- `card_class:` (string) - Classes for each card's surface (Poetry's Card).
- `column_class:` (string) - Classes for each column's panel.
- `columns:` (any) - The columns, left to right: { id:, name: } hashes, with any other keys the header block reads.
- `data:` (any) - The cards: { id:, name:, column: } hashes, column: naming a column's id, in order; any other keys ride along to the card block. A card whose column: names no column is not shown.
- `label:` (string) - The board's accessible name; "Kanban board" when blank.
Slots: header (A column's header, drawn from the column's hash (the block takes it). Without it the column's name shows.; with_header yields NOTHING to the block - no |param|, write content directly), card (A card's content, drawn from the item's hash (the block takes it). Without it the item's name shows in medium type.; with_card yields NOTHING to the block - no |param|, write content directly).
- PART `kibo-ui-kanban` - The board: a named region that scrolls sideways when its columns are wider than it | states: data-dragging (a card is lifted) | vars: --kibo-ui-kanban-column-min (the narrowest a column gets before the board scrolls (12rem))
- PART `kibo-ui-kanban-grid` - The row of columns
- PART `kibo-ui-kanban-board` - One column: its header over its scrolling cards, the drop target | states: data-over (the lifted card's centre is nearest this column's own)
- PART `kibo-ui-kanban-header` - The column's header
- PART `kibo-ui-kanban-cards` - The column's list of cards, inside Poetry's scroll area
- PART `kibo-ui-kanban-item` - One card's place: focusable, the element a drag starts on | states: data-lifted (lifted by the keyboard, or the copy that follows the pointer); data-ghost (the faded copy showing where a dragged card would land); data-overlay (the copy that follows the pointer); data-settling (the dropped card, hidden while the copy settles over it)
- PART `kibo-ui-kanban-name` - A card's name when no card block is given
- PART `kibo-ui-kanban-instructions` - The hidden keyboard instructions every card is described by
- WIRING root: `community--kibo-ui-kanban` registers; values picked_message, over_message, moved_message, dropped_message, cancelled_message
- WIRING board: `community--kibo-ui-kanban` targets board
- WIRING cards: `community--kibo-ui-kanban` targets list
- WIRING item: `community--kibo-ui-kanban` actions key on keydown; targets item
- RULE: columns: is a list of { id:, name: } hashes and data: a list of { id:, name:, column: } hashes, column: naming a column's id; any other keys ride along to the blocks. Ids are unique.
- RULE: with_header { |column| } draws a column's header and with_card { |item| } a card's content, from the hashes as given; without them the column's and the card's name show.
- RULE: Give the board a height with class: (h-[26rem]) for its columns to scroll; a column is at least --kibo-ui-kanban-column-min wide (12rem), and the board scrolls sideways past that.
- RULE: Listen for community--kibo-ui-kanban:change (detail { data }, every card as { id, column } in order) to keep a move; it posts nothing.
