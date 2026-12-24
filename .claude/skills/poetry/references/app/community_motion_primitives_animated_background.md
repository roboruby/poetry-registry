# community_motion_primitives_animated_background - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_animated_background (`motion_primitives_animated_background`)

Class: Community::MotionPrimitivesAnimatedBackground::Component - BEM block `community-motion_primitives_animated_background`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `animate:` (boolean) - default true - Turns the motion off; the effect renders its finished state either way.
- `background_class:` (string) - Classes for the moving background (rounded-lg bg-muted).
- `default_value:` (string) - The id active on first render; none leaves every item at rest.
- `duration:` (any) - default "normal" - How long the motion runs: a duration token (fast, normal, slow) or milliseconds.
- `hover:` (boolean) - default false - Follows the pointer and keyboard focus instead of clicks.
- `spring:` (any) - one of gentle|snappy|bouncy, default nil - The spring: a token (gentle, snappy, bouncy), or its own numbers as { stiffness:, damping:, mass: } (stiffness and mass above 0, damping 0 or more, mass 1 when left out).
Slots: items (One item, the block its content: id: (the original's data-id), as: :button (default), :a with href:, or :div; class: and other attributes go on the item.; many; with_item yields NOTHING to the block - no |param|, write content directly).
- PART `motion-primitives-animated-background` - The controller's element, display: contents inside a poetry_layout_group that wears class:
- PART `motion-primitives-animated-background-item` - One item: relative inline-flex | states: data-checked ("true" on the active item, "false" on the rest)
- PART `motion-primitives-animated-background-background` - The background inside each item, shown on the active one only (a layout-group item)
- PART `motion-primitives-animated-background-content` - The item's content, above the background
- WIRING root: `community--motion-primitives-animated-background` registers; values hover, fade; actions choose on click, enter on mouseover, leave on mouseout, enter on focusin, leave on focusout
- WIRING item: `community--motion-primitives-animated-background` targets item
- WIRING background: `community--motion-primitives-animated-background` targets background
- RULE: class: lays the items out (flex, grid) on the group; background_class: paints the moving background (rounded-lg bg-muted); each with_item's class: styles the item, its data-checked state included.
- RULE: Click mode keeps the last clicked item active; hover: true follows pointer and focus and clears on leave.
- RULE: Each change dispatches community--motion-primitives-animated-background:change with { value } (an id or null).
