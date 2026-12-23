# community_motion_primitives_accordion - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_accordion (`motion_primitives_accordion`)

Class: Community::MotionPrimitivesAccordion::Component - BEM block `community-motion_primitives_accordion`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `effect:` (symbol) - one of fade|scale, default "fade" - How a panel enters and leaves: :fade (height and opacity) or :scale (height, opacity and scale).
- `indicator:` (boolean) - default true - Shows Poetry's chevron; false for a trigger that draws its own.
- `open:` (any) - The value of the section rendered open on load; none by default.
- `transition:` (any) - The original's transition for the height and the content: { duration: 0.2, ease: "easeInOut" } or { type: "spring", stiffness: 120, damping: 20 }; 0.2 s eased in and out when left out.
- `variants:` (any) - The original's variants, { expanded: { opacity: 1, scale: 1 }, collapsed: { opacity: 0, scale: 0.7 } }: the content leaves for collapsed and comes back to its own style (opacity, scale, x, y, rotate, filter). Replaces effect:.
Slots: items (One section: value: (its open-state key), title: (the trigger's text) and a block of panel content; class: lands on the section.; many; with_item yields NOTHING to the block - no |param|, write content directly).
- PART `motion-primitives-accordion` - The wrapper around Poetry's accordion; its data-effect picks the panel motion | states: data-effect=fade|scale|variants (always - the panel motion); data-indicator (false when indicator: false hides the chevron) | vars: --motion-primitives-accordion-duration (the transition's length (a spring's settling time)); --motion-primitives-accordion-easing (the transition's timing function (a spring as linear())); --motion-primitives-accordion-delay (the transition's delay); --motion-primitives-accordion-opacity (collapsed opacity (variants:)); --motion-primitives-accordion-scale (collapsed scale (variants:)); --motion-primitives-accordion-translate (collapsed x and y (variants:)); --motion-primitives-accordion-rotate (collapsed rotation (variants:)); --motion-primitives-accordion-filter (collapsed filter (variants:))
- RULE: Items via with_item(value:, title:) { panel content }; value is the open-state key.
- RULE: One section is open at a time and its own trigger closes it again; open: names the section rendered open on load.
- RULE: effect: :fade grows the height and fades the content in; :scale also scales it up from 70%.
- RULE: variants: { expanded:, collapsed: } (opacity, scale, x, y, rotate, filter) and transition: (duration and ease, or type: "spring" with stiffness and damping or bounce) take the original's motion values.
- RULE: title: takes markup (an icon beside the text); indicator: false drops the chevron, and group-aria-expanded/accordion-trigger: turns the host's own.
