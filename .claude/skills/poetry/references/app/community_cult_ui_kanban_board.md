# community_cult_ui_kanban_board - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_kanban_board (`cult_ui_kanban_board`)

Class: Community::CultUiKanbanBoard::Component - BEM block `community-cult_ui_kanban_board`.
- `columns:` (any) - The columns, in order: a list of { id:, title:, status:, cards: } hashes. status: is todo, in-progress or done (the id when blank, todo when neither names one). Each card is { id:, title:, tags: [ { label:, variant: } ], assignee: { name:, avatar: }, date: }; tags:, assignee: and date: may be left out, and avatar: is an image URL (initials without one).
- `label:` (string) - The board's accessible name; "Kanban board" when blank.
- PART `cult-ui-kanban-board` - The named scroll region holding the board; the controller rides here
- PART `cult-ui-kanban-board-grid` - The row of columns
- PART `cult-ui-kanban-board-column` - One column | states: data-status=todo|in-progress|done (always)
- PART `cult-ui-kanban-board-header` - The column's glyph, title and count; fades down on load
- PART `cult-ui-kanban-board-glyph` - The column's status glyph, in its own colour
- PART `cult-ui-kanban-board-title` - The column's title, which names its list
- PART `cult-ui-kanban-board-count` - The number of cards in the column; pops when it changes
- PART `cult-ui-kanban-board-zone` - The drop target under the header | states: data-drag-over (present while a card is dragged over it)
- PART `cult-ui-kanban-board-indicator` - The line that shows at the top of a drop target
- PART `cult-ui-kanban-board-list` - The column's list of cards
- PART `cult-ui-kanban-board-card` - One card: focusable, draggable, named by its title | states: data-dragging (present while the card is dragged)
- PART `cult-ui-kanban-board-tags` - The card's tags
- PART `cult-ui-kanban-board-tag` - One tag chip | states: data-variant=feature|bug|design|done|improvement|docs (always)
- PART `cult-ui-kanban-board-card-title` - The card's title; struck through in a done column
- PART `cult-ui-kanban-board-footer` - The card's avatar and date
- PART `cult-ui-kanban-board-date` - The card's date
- PART `cult-ui-kanban-board-hint` - The keyboard hint every card is described by, hidden
- PART `cult-ui-kanban-board-live` - The polite live region that announces a move
- WIRING root: `community--cult-ui-kanban-board` registers; values moved_message
- WIRING column: `community--cult-ui-kanban-board` targets column
- WIRING count: `community--cult-ui-kanban-board` targets count
- WIRING zone: `community--cult-ui-kanban-board` actions over on dragover, leave on dragleave, drop on drop; targets zone
- WIRING list: `community--cult-ui-kanban-board` targets list
- WIRING card: `community--cult-ui-kanban-board` actions start on dragstart, finish on dragend, key on keydown; targets card
- WIRING live: `community--cult-ui-kanban-board` targets live
- RULE: columns: is a list of { id:, title:, status:, cards: } hashes; status: is todo, in-progress or done and picks the glyph (done also dims its cards and strikes their titles).
- RULE: A card is { id:, title:, tags: [ { label:, variant: } ], assignee: { name:, avatar: }, date: }; variant: is feature, bug, design, done, improvement or docs. Card ids are unique on the board.
- RULE: A card dragged onto another column, or moved with Left and Right while focused, goes to the end of that column, and the board dispatches community--cult-ui-kanban-board:move with detail { cardId, fromColumnId, toColumnId }. It posts nothing: listen for the event to keep the move.
