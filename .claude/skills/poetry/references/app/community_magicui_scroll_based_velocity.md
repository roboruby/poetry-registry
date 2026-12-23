# community_magicui_scroll_based_velocity - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_scroll_based_velocity (`magicui_scroll_based_velocity`)

Class: Community::MagicuiScrollBasedVelocity::Component - BEM block `community-magicui_scroll_based_velocity`.
Slot REQUIRED: with_row (at least one row) - a call without it raises.
- `pause_label:` (string) - The pause button's accessible name; defaults to "Pause animation".
- `play_label:` (string) - The same button's name while paused; defaults to "Play animation".
Slots: rows (One looping row, its content as the block. base_velocity: (5) is the percent of the row's width it travels each second, direction: 1 runs left and -1 right, scroll_reactivity: false keeps it at its base speed, repeat: (6, 2 to 6) the copies the server renders, label: the row's accessible name.; many; with_row yields NOTHING to the block - no |param|, write content directly; with_row keywords: base_velocity:, direction:, scroll_reactivity:, repeat:, label: ONLY; with_row REQUIRES a content block (the row's content)).
- PART `magicui-scroll-based-velocity` - The root, holding the rows and the pause button; set the type size here | states: data-paused (the pause button holds every row still)
- PART `magicui-scroll-based-velocity-row` - One row, a poetry_marquee (its marquee parts are inside) | states: data-scroll-reactivity ("false" when the row ignores the scroll)
- PART `magicui-scroll-based-velocity-toggle` - The pause and play button under the rows
- WIRING root: `community--magicui-scroll-based-velocity` registers
- WIRING row: `community--magicui-scroll-based-velocity` targets row
- WIRING toggle: `community--magicui-scroll-based-velocity` actions toggle on click; targets toggle
- RULE: Each with_row block is one row's content, repeated end to end with no gap: give it its own spacing (a trailing px-4 or mx-2 on the items) and no ids or controls a reader needs.
- RULE: base_velocity: is the share of the row's own width it travels per second at rest (5 = 5%); direction: -1 runs it the other way.
