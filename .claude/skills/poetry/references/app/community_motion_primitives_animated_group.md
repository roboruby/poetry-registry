# community_motion_primitives_animated_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_animated_group (`motion_primitives_animated_group`)

Class: Community::MotionPrimitivesAnimatedGroup::Component - BEM block `community-motion_primitives_animated_group`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `as:` (symbol) - one of div|ul|ol|section|nav|span, default "div" - The element the group renders as.
- `item_as:` (symbol) - one of div|li|section|article|span, default "div" - The element each item renders as; li inside a ul or ol.
- `preset:` (symbol) - default "fade" - The effect each item plays: fade, slide, scale, blur, blur-slide, zoom, flip, bounce, rotate or swing.
- `step:` (float) - default 0.1 - Seconds between one item's start and the next.
- `variants:` (any) - The original's variants, { item: { hidden:, visible: }, container: { hidden:, visible: } }, in the original's keys (opacity, x, y, scale, rotateX, filter; a transition: in visible). Each item runs from hidden to visible; container's visible transition: staggerChildren and delayChildren order them. Without item the preset plays; without container the group fades in a step apart.
Slots: items (One animated child of the group, as the block.; many; with_item yields NOTHING to the block - no |param|, write content directly; with_item REQUIRES a content block (the animated content)).
- PART `motion-primitives-animated-group` - The group; its items enter in order
- PART `motion-primitives-animated-group-item` - One animated child
- WIRING root: `community--motion-primitives-animated-group` registers; values preset, step, variants (if)
- RULE: Each with_item block is one animated child; a group of cards, list rows or logos is the use. The group is the finished state, so it reads right without JavaScript.
- RULE: preset: picks the effect (fade, slide, scale, blur, blur-slide, zoom, flip, bounce, rotate, swing); step: is the seconds between items. Use as: :ul with item_as: :li for a list.
- RULE: variants: takes the original's { item: { hidden:, visible: }, container: { hidden:, visible: } }: visible's transition: times each item, and container's visible transition: staggerChildren and delayChildren order them.
