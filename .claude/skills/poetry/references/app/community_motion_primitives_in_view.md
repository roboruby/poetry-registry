# community_motion_primitives_in_view - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_in_view (`motion_primitives_in_view`)

Class: Community::MotionPrimitivesInView::Component - BEM block `community-motion_primitives_in_view`.
- `amount:` (float) - default 0.0 - How much of it (0 to 1) must be visible to count as in view.
- `as:` (symbol) - one of div|section|article|span|ul|ol|li|p|header|footer, default "div" - The element it renders as.
- `duration:` (float) - default 0.5 - Seconds the transition takes.
- `effect:` (symbol) - one of fade|slide_up|slide_down|scale|blur, default "fade" - The hidden look it eases from: fade, slide_up, slide_down, scale or blur.
- `margin:` (string) - default "0px" - The viewport margin for the in-view test, in px or %.
- `once:` (boolean) - default false - Stays shown after the first reveal instead of hiding again when it leaves.
- `transition:` (any) - The original's transition for variants:, e.g. { duration: 0.3, ease: "easeInOut" } or { type: "spring", bounce: 0.2 }; a variant's own transition: wins.
- `variants:` (any) - The original's variants, { hidden: { opacity: 0, y: 100 }, visible: { opacity: 1, y: 0 } }: it starts hidden and runs to visible on entering, back on leaving. Replaces effect: and duration:.
- PART `motion-primitives-in-view` - The wrapper that eases in | states: data-hidden (while the controller holds it off screen); data-effect (always: the hidden look, or variants when variants: plays) | vars: --motion-primitives-in-view-duration (seconds the transition takes)
- WIRING root: `community--motion-primitives-in-view` registers; values once, margin, amount, variants (if), transition (if)
- RULE: An entrance for content already on the page: it never hides anything for good, and reads the same without it.
- RULE: effect: picks the hidden look (fade, slide_up, slide_down, scale, blur); once: keeps it shown after the first reveal.
- RULE: variants: { hidden:, visible: } and transition: take the original's motion values (opacity, x, y, scale, filter; duration, ease, type: "spring") in place of effect: and duration:.
