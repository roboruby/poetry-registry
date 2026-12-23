# community_kibo_ui_marquee - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_marquee (`kibo_ui_marquee`)

Class: Community::KiboUiMarquee::Component - BEM block `community-kibo_ui_marquee`.
- `direction:` (symbol) - one of left|right, default "left" - Which way the items travel: left or right.
- `duration:` (integer) - default 29 - Seconds for one copy to travel its own length (1 to 600).
- `fade:` (boolean) - default true - Draws the 96px fades into the page's background at both ends.
- `item_class:` (string) - Classes added to every item's wrapper (the original's MarqueeItem className).
- `label:` (string) - The region's accessible name, such as "Our community".
- `pause_on_hover:` (boolean) - default true - Holds the loop still while the pointer is over it.
- `repeat:` (integer) - default 4 - How many copies make the loop (2 to 6).
Slots: items (One thing that scrolls: an image, a logo or text, in order.; many).
- PART `kibo-ui-marquee` - The clipped box around the loop, a poetry_marquee inside (its marquee parts are inside) | states: data-pause-on-hover (pause_on_hover: true - hovering holds the loop still)
- PART `kibo-ui-marquee-fade` - One edge fade, an overlay on the left and right when fade: is true | states: data-side=left|right (always - the edge it covers)
- PART `kibo-ui-marquee-item` - One item's wrapper: 8px each side, never shrinking
- RULE: Each with_item is one thing that scrolls (an image, a logo, a word); the marquee repeats the items, so they carry no ids and no controls a reader needs (the copies are aria-hidden and inert).
- RULE: Give label: so the region has a name; keep the pause control, a loop this long needs one.
- RULE: duration: is seconds per copy: the copy's width in pixels divided by the speed you want in pixels a second.
