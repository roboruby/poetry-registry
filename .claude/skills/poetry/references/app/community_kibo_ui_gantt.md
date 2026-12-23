# community_kibo_ui_gantt - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_gantt (`kibo_ui_gantt`)

Class: Community::KiboUiGantt::Component - BEM block `community-kibo_ui_gantt`.
- `add_item:` (boolean) - Shows the add button in the column under the pointer; on unless read_only:.
- `create_marker:` (boolean) - Shows the marker trigger over the header; on unless read_only:.
- `features:` (any) - default [] - The features: { id:, name:, start_at:, end_at:, status: { name:, color: }, group:, lane:, owner: { name:, image: } } hashes.
- `label:` (string) - The board's accessible name; "Timeline" when blank.
- `markers:` (any) - default [] - The markers: { id:, date:, label:, class: } hashes; class: tints the label and the line in place of bg-card.
- `menu:` (boolean) - Gives each card the right-click menu; on unless read_only:.
- `range:` (symbol) - one of daily|monthly|quarterly, default "monthly" - The column unit: :monthly (a month a column, years over months), :quarterly (quarters over months) or :daily (months over days).
- `read_only:` (boolean) - default false - Leaves out moving and resizing, the menus' changes, the add button and the marker trigger.
- `show_today:` (boolean) - default true - Draws the today line and its label.
- `sidebar:` (boolean) - default true - Renders the sidebar of groups, names and durations.
- `today:` (any) - The day the today line marks and the board opens on (a Date, a Time or an ISO string); Date.current when blank.
- `zoom:` (integer) - default 100 - The column width, in percent of 150px (monthly), 100px (quarterly) or 50px (daily).
- PART `kibo-ui-gantt` - The board: a named region that scrolls both ways, the sidebar beside the timeline | states: data-sidebar (the sidebar is shown); data-read-only (nothing on the board moves); data-range=daily|monthly|quarterly (always - the column unit) | vars: --kibo-ui-gantt-column-width (a column's width: the range's width times zoom:)
- PART `kibo-ui-gantt-sidebar` - The sidebar, held at the left while the timeline scrolls
- PART `kibo-ui-gantt-sidebar-header` - The sidebar's head: Issues and Duration
- PART `kibo-ui-gantt-sidebar-group` - One group of rows, named
- PART `kibo-ui-gantt-sidebar-group-name` - The group's name
- PART `kibo-ui-gantt-sidebar-item` - One row's button: it scrolls the timeline to the row and dispatches :select
- PART `kibo-ui-gantt-sidebar-item-status` - The dot in the row's status colour, named by the status
- PART `kibo-ui-gantt-sidebar-item-name` - The feature's (or the lane's) name
- PART `kibo-ui-gantt-sidebar-item-duration` - How long the row runs; the controller rewrites it after a move
- PART `kibo-ui-gantt-timeline` - The timeline: the header over the columns, the rows, the markers
- PART `kibo-ui-gantt-header` - The header row, held at the top while the board scrolls
- PART `kibo-ui-gantt-header-block` - A year, a quarter or a month of the header
- PART `kibo-ui-gantt-header-title` - The block's title, held at the left edge of the timeline
- PART `kibo-ui-gantt-header-cell` - A column's heading: a month, or a day and its weekday
- PART `kibo-ui-gantt-body` - The rows over the columns
- PART `kibo-ui-gantt-columns` - The ruled columns behind the rows
- PART `kibo-ui-gantt-column` - One column | states: data-secondary (a weekend day, on the secondary fill)
- PART `kibo-ui-gantt-adder` - The add button in the column under the pointer | states: data-shown (shown)
- PART `kibo-ui-gantt-features` - The rows, in groups
- PART `kibo-ui-gantt-group` - One group's rows, below a gap the group's name takes in the sidebar
- PART `kibo-ui-gantt-row` - One row of the timeline
- PART `kibo-ui-gantt-feature` - A feature's card in its place, the element a drag moves | states: data-dragging (a pointer is moving it or one of its edges)
- PART `kibo-ui-gantt-feature-button` - The card's button: a drag or the arrow keys move it, a click selects it
- PART `kibo-ui-gantt-feature-name` - The feature's name, cut short where it does not fit
- PART `kibo-ui-gantt-feature-handle` - An edge a drag stretches | states: data-edge=start|end (always - which edge)
- PART `kibo-ui-gantt-feature-handle-date` - The edge's date, shown while it is hovered or dragged
- PART `kibo-ui-gantt-marker` - A marker: its label at the top and its line down the board
- PART `kibo-ui-gantt-today` - The today line and its label
- PART `kibo-ui-gantt-marker-label` - The label: the name, the date opening below it on hover
- PART `kibo-ui-gantt-marker-date` - The marker's date
- PART `kibo-ui-gantt-marker-line` - The line down the board
- PART `kibo-ui-gantt-creator` - The marker trigger over the header, at the pointer's day
- PART `kibo-ui-gantt-creator-date` - The day the trigger would mark
- WIRING root: `community--kibo-ui-gantt` registers; values range, column_width, start, today, read_only, words; actions choose on poetry:menu:select, morphed on turbo:morph-element
- WIRING timeline: `community--kibo-ui-gantt` actions hover on pointermove, leave on pointerleave; targets timeline
- WIRING feature: `community--kibo-ui-gantt` targets feature
- WIRING grip: `community--kibo-ui-gantt` actions key on keydown, release on keyup, flush on focusout, open on click
- WIRING item: `community--kibo-ui-gantt` actions pick on click; targets item
- WIRING adder: `community--kibo-ui-gantt` actions add on click; targets adder
- WIRING creator: `community--kibo-ui-gantt` targets creator
- WIRING creator_button: `community--kibo-ui-gantt` actions create on click, nudge on keydown
- WIRING marker: `community--kibo-ui-gantt` targets marker
- RULE: features: is an array of { id:, name:, start_at:, end_at:, status: { name:, color: }, group:, lane:, owner: { name:, image: } } hashes; a feature with no start_at: or end_at: is left off.
- RULE: Give the board a height with class: (h-96, max-h-[32rem]); it scrolls both ways inside it.
- RULE: A drop or an arrow key moves a feature in the browser and dispatches community--kibo-ui-gantt:move with { id, startAt, endAt } (ISO dates); nothing posts. read_only: true leaves every change out.
- RULE: A status colour or a marker tint is the host's data: the colour is written as an inline style, the tint is classes the host's stylesheet must hold.
