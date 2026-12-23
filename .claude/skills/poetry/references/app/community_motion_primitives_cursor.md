# community_motion_primitives_cursor - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_cursor (`motion_primitives_cursor`)

Class: Community::MotionPrimitivesCursor::Component - BEM block `community-motion_primitives_cursor`.
- `attach_to_parent:` (boolean) - default false - Covers only the parent element, showing while the mouse is over it.
- `presence:` (symbol) - one of none|fade|scale, default "none" - How the content appears and leaves: none, fade or scale.
- `spring:` (symbol) - one of gentle|snappy|bouncy - Trails the mouse on a spring (gentle, snappy or bouncy); unset follows it exactly.
- `spring_config:` (any) - The original's springConfig for following the mouse: { stiffness:, damping:, mass: } or { bounce:, duration: } (0.8 s when left out). Replaces spring:.
- `transition:` (any) - The original's transition for variants:, e.g. { ease: "easeInOut", duration: 0.15 } or { type: "spring", duration: 0.3, bounce: 0.1 }.
- `variants:` (any) - The original's presence variants, { initial: { scale: 0.3, opacity: 0 }, animate: { scale: 1, opacity: 1 }, exit: { scale: 0.3, opacity: 0 } }, in its keys (height: "auto" too). Replaces presence:.
- PART `motion-primitives-cursor` - The fixed, click-through layer centred on the mouse | states: data-visible (the cursor shows: always page-wide, while the mouse is over the parent when attached); data-gone (with variants:, the content has run its exit and is hidden) | vars: --cursor-x (the mouse's x in the viewport (the centre until it moves)); --cursor-y (the mouse's y in the viewport (the centre until it moves))
- PART `motion-primitives-cursor-content` - The content, which appears and leaves as presence: says
- WIRING root: `community--motion-primitives-cursor` registers; values attach, spring, variants (if), transition (if)
- RULE: Give it a content block: the cursor is whatever the block holds.
- RULE: With attach_to_parent: true, place it as a child of the element it covers; without it, render it once per page.
- RULE: The cursor is decoration (aria-hidden): never put information or controls in it.
- RULE: Listen for community--motion-primitives-cursor:move (detail x, y) where the original passed onPositionChange.
- RULE: variants: { initial:, animate:, exit: } with transition:, and spring_config: { stiffness:, damping: } or { bounce:, duration: }, take the original's own motion values in place of presence: and spring:.
