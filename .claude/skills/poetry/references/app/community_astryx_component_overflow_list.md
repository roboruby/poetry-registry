# community_astryx_component_overflow_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_overflow_list (`astryx_component_overflow_list`)

Class: Community::AstryxComponentOverflowList::Component - BEM block `community-astryx_component_overflow_list`.
Content block REQUIRED (the items: list.item { ... } for each) - a blockless call raises.
- `behavior:` (symbol) - one of observe_self|observe_parent, default "observe_self" - :observe_self fits the row's own width; :observe_parent fits its parent's, the row sized by its content.
- `collapse_from:` (symbol) - one of start|end, default "end" - :end hides the last items and puts the indicator after; :start hides the first and puts it before.
- `gap:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10, default 2 - The gap between items: a step of the spacing scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10).
- `max_rows:` (integer) - Wraps the items across up to this many rows before collapsing the rest. Unset or 1 is one line.
- `max_visible_items:` (integer) - Items ever shown, even when all fit; the rest go behind the indicator. A smaller value than min_visible_items yields to it.
- `min_visible_items:` (integer) - default 0 - Items always shown, even when they do not fit.
Slots: overflow (The indicator shown while items are hidden: a button, a badge or a dropdown menu, with list.overflow_count inside for the hidden count.).
- PART `astryx-component-overflow-list` - The row: a clipped flex line, or rows that wrap with max_rows: | states: data-collapse-from=start|end (always); data-behavior=observe-self|observe-parent (always); data-multi-row (set when max_rows: is above 1); data-overflowing (set while any item is hidden); data-in-flex-row (set by the controller when the parent lays the row out in a flex row) | vars: --astryx-component-overflow-list-floor (The row's minimum width: the fewest items it keeps and the indicator); --astryx-component-overflow-list-preferred (In a flex row, the row's width with every item it may show); --astryx-component-overflow-list-max-height (With max_rows:, the height of that many rows and their gaps)
- PART `astryx-component-overflow-list-item` - One item's box, hidden while it does not fit | states: data-astryx-component-overflow-list-index (always: the item's place in the list, from 0)
- PART `astryx-component-overflow-list-overflow` - The indicator's box, hidden while every item shows
- PART `astryx-component-overflow-list-count` - Words drawn from an attribute with the hidden count; the span holds no text | states: data-astryx-component-overflow-list-template (always: the words, %{count} standing for the number); data-astryx-component-overflow-list-text (always: the words drawn, the number in place; the controller rewrites it)
- WIRING root: `community--astryx-component-overflow-list` registers; values min_visible, max_visible (if capped?), max_rows, collapse_from, observe_parent; actions morphed on turbo:morph-element
- WIRING item: `community--astryx-component-overflow-list` targets item
- WIRING overflow: `community--astryx-component-overflow-list` targets overflow
- WIRING count: `community--astryx-component-overflow-list` targets count
- WIRING row: `community--astryx-component-overflow-list` targets row
- RULE: Add each item with list.item { ... }; one block is one item, however much markup it holds.
- RULE: The indicator is list.with_overflow { ... }: put list.overflow_count("+%{count} more") inside a button, a badge or a menu trigger. Give that button no aria-label of your own: the controller names it with the drawn words, count included.
- RULE: A menu indicator lists every item as a row with list.row_attributes(index); the browser shows only the hidden ones.
- RULE: Make the indicator a control (a dropdown menu) when people need the hidden items; a count alone only says they exist.
- RULE: Listen for community--astryx-component-overflow-list:overflow-change ({ indexes }) to feed hidden items into a menu the page already has.
