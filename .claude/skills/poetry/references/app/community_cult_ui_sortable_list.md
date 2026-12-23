# community_cult_ui_sortable_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_sortable_list (`cult_ui_sortable_list`)

Class: Community::CultUiSortableList::Component - BEM block `community-cult_ui_sortable_list`.
- `addable:` (boolean) - default false - Renders a blank row (the block called with { id: "new", text: "" }) that a --add command appends, titled "Item" and its number.
- `items:` (any) - default [] - The rows, in order: a list of { id:, text:, checked: } hashes (checked: false when left out). Other keys are passed to the block with the item.
- `label:` (string) - The list's accessible name; "Sortable list" when blank.
- `max_items:` (integer) - The most rows the list holds: buttons that send it --add are disabled at that many.
- `open:` (string) - The id of the row rendered open, on the block's content.
- PART `cult-ui-sortable-list` - The list's box, in the dark scheme in both; the controller rides here
- PART `cult-ui-sortable-list-list` - The list of rows, named by label:
- PART `cult-ui-sortable-list-item` - One row and its delete pod: a tab stop named by its title, moved by Up and Down | states: data-open (present while the row is open on its panel); data-dragging (present while the row is dragged, until it settles); data-leaving (present while a deleted row fades out); data-opening (present for the moment the panel's entrance plays); data-closing (present for the moment the title's entrance plays)
- PART `cult-ui-sortable-list-row` - The dark rounded row; it narrows while checked
- PART `cult-ui-sortable-list-body` - The row's content
- PART `cult-ui-sortable-list-lead` - The checkbox, the number and the title; hidden while open
- PART `cult-ui-sortable-list-check` - The box round the row's checkbox
- PART `cult-ui-sortable-list-number` - The row's place in the list
- PART `cult-ui-sortable-list-heading` - The title, and Delete in its place while checked
- PART `cult-ui-sortable-list-title` - The row's title, which names it
- PART `cult-ui-sortable-list-delete` - The red Delete shown in place of the title while checked
- PART `cult-ui-sortable-list-extra` - The settings button and the panel, when a block is given
- PART `cult-ui-sortable-list-open` - The settings button that opens the row
- PART `cult-ui-sortable-list-panel` - The block's content, shown while the row is open
- PART `cult-ui-sortable-list-content` - The block's content, under the close button
- PART `cult-ui-sortable-list-close` - The button at the panel's top right that closes the row
- PART `cult-ui-sortable-list-connector` - The dark seam between a checked row and its pod
- PART `cult-ui-sortable-list-pod` - The pod beside a checked row, holding the trash button
- PART `cult-ui-sortable-list-remove` - The trash button that deletes the row
- PART `cult-ui-sortable-list-hint` - The keyboard hint every row is described by, hidden
- PART `cult-ui-sortable-list-live` - The polite live region that announces a move, an addition or a deletion
- PART `cult-ui-sortable-list-blank` - The template of the row --add appends
- WIRING root: `community--cult-ui-sortable-list` registers; values max_items (if), new_text (if addable), moved_message, removed_message, added_message (if addable); actions command on command, checked on poetry:checkbox:change, typed on input, morphed on turbo:morph-element
- WIRING list: `community--cult-ui-sortable-list` targets list
- WIRING item: `community--cult-ui-sortable-list` actions key on keydown, press on pointerdown; targets item
- WIRING open: `community--cult-ui-sortable-list` actions open on click
- WIRING close: `community--cult-ui-sortable-list` actions close on click
- WIRING remove: `community--cult-ui-sortable-list` actions remove on click
- WIRING live: `community--cult-ui-sortable-list` targets live
- WIRING blank: `community--cult-ui-sortable-list` targets blank
- RULE: items: is a list of { id:, text:, checked: } hashes in order; ids are unique. Any other keys ride along to the block, which is called with each item and is the content the row opens on.
- RULE: A row is checked, dragged and moved by Up and Down in the browser; the list dispatches community--cult-ui-sortable-list:check, :reorder, :remove, :add and :reset and posts nothing.
- RULE: Page buttons command the list with commandfor: its id: --add (with addable: true), --reset and --close. max_items: disables the --add buttons once the list holds that many rows.
- RULE: Inside the block, an input with data-cult-ui-sortable-list-field="title" retitles its row as it is typed in, and an element with data-cult-ui-sortable-list-echo (a number of characters) shows the title.
