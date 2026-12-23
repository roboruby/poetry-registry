# community_magicui_animated_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_animated_list (`magicui_animated_list`)

Class: Community::MagicuiAnimatedList::Component - BEM block `community-magicui_animated_list`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `delay:` (integer) - default 1000 - Milliseconds between one item's arrival and the next.
Slots: items (One item of the list, as the block. Declare them in the order they arrive; the list shows the last on top. id: names the item (the React key), so a Turbo Stream can replace or remove it and a morph keeps it.; many; with_item yields NOTHING to the block - no |param|, write content directly; with_item keywords: id: ONLY; with_item REQUIRES a content block (the item's content)).
- PART `magicui-animated-list` - The list, a poetry_animated_list: a column with the newest item on top | vars: --magicui-animated-list-gap (the space between items (1rem))
- PART `magicui-animated-list-item` - One item's place: hidden until its turn, then it springs in from the top and its row grows, pushing the items below it down | vars: --magicui-animated-list-delay (how long after the list renders its turn comes)
- PART `magicui-animated-list-item-content` - The item's content, laid out at full size inside the growing row
- WIRING root: `community--magicui-animated-list` registers; values delay
- RULE: Declare the items in the order they arrive: the first with_item shows at once at the bottom, each later one a delay: after the last, on top.
- RULE: It plays once per page load, so keep the total (items x delay) to what a visitor will watch.
- RULE: For live items give the list an id: and turbo_stream.prepend an element (w-full) to it: it arrives a delay: after the last item's turn, as the original's do. Give each with_item an id: so a stream can remove it and a morph keeps it.
