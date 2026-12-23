# community_magicui_marquee - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_marquee (`magicui_marquee`)

Class: Community::MagicuiMarquee::Component - BEM block `community-magicui_marquee`.
Content block REQUIRED (the items that scroll) - a blockless call raises.
- `duration:` (integer) - default 40 - Seconds for one copy to travel its length.
- `label:` (string) - The region's accessible name, such as "Reviews".
- `pause_on_hover:` (boolean) - default false - Holds the loop still while the pointer is over it.
- `repeat:` (integer) - default 4 - How many copies of the items make the loop (2 to 6).
- `reverse:` (boolean) - default false - Runs the loop the other way: right, or down when vertical.
- `vertical:` (boolean) - default false - Scrolls up (or down with reverse:) in a column.
- PART `magicui-marquee` - The padded box around the loop, a poetry_marquee (its marquee parts are inside) | states: data-pause-on-hover (pause_on_hover: true - hovering holds the loop still); data-vertical (vertical: true - the loop is a column)
- RULE: The block is the items, side by side; the marquee repeats them, so they carry no ids and no controls a reader needs (the copies are aria-hidden and inert).
- RULE: Give label: so the region has a name; keep the pause control, a loop this long needs one.
