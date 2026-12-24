# community_motion_primitives_text_loop - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_text_loop (`motion_primitives_text_loop`)

Class: Community::MotionPrimitivesTextLoop::Component - BEM block `community-motion_primitives_text_loop`.
- `interval:` (float) - default 2 - Seconds each phrase shows.
- `items:` (list) - default [] - The phrases, the first one first (at least two); or give each its markup with with_item.
- `mode:` (symbol) - one of pop_layout|sync|wait, default "pop_layout" - pop_layout or sync: the next phrase comes in as the last leaves; wait: it comes in once the last has left.
- `transition:` (any) - The original's transition: { duration: 0.3 } (its default once variants: is given), an ease, or { type: "spring", stiffness: 900, damping: 80, mass: 10 }.
- `trigger:` (boolean) - default true - Whether it loops; false keeps the first phrase still.
- `variants:` (any) - The original's variants, { initial:, animate:, exit: }, each a look in opacity, x, y, scale, rotate, rotateX, rotateY and filter: a waiting phrase rests at initial, the showing one at animate, the leaving one runs to exit. Left out with transition: given, the original's rise and fade of 20px.
Slots: phrases (The items as markup, in place of items:: with_item (label: what a screen reader hears; other options go on the item).; many; types item - one with_<type> setter each, options as keywords; with_item yields NOTHING to the block - no |param|, write content directly).
- PART `motion-primitives-text-loop` - The inline wrapper | states: data-variants (variants: or transition: given: the item's stylesheet runs the phrases); data-mode (wait when the next phrase waits for the last to leave) | vars: --motion-primitives-text-loop-duration (the transition's length (a spring's settling time)); --motion-primitives-text-loop-easing (the transition's timing function (a spring as linear())); --motion-primitives-text-loop-delay (the transition's delay); --motion-primitives-text-loop-initial-opacity (a waiting phrase's opacity; likewise translate, scale, transform and filter, and the animate- and exit- looks)
- WIRING root: `community--motion-primitives-text-loop` registers
- RULE: The first item is what renders and what a screen reader hears; order the items so the page reads right with only it.
- RULE: It loops forever, so use it as decoration, never for content a reader must catch.
- RULE: with_item takes markup in place of items:. It is drawn aria-hidden, so no links or buttons in it; label: is what a screen reader hears when the first one's text does not say it.
- RULE: variants: { initial:, animate:, exit: } (opacity, x, y, scale, rotate, rotateX, rotateY, filter) and transition: (duration and ease, or type: "spring" with stiffness and damping) take the original's motion values; listen for community--motion-primitives-text-loop:change (detail index) where the original took onIndexChange.
