# community_motion_primitives_dock - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_dock (`motion_primitives_dock`)

Class: Community::MotionPrimitivesDock::Component - BEM block `community-motion_primitives_dock`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `animate:` (boolean) - default true - Turns the motion off; the effect renders its finished state either way.
- `distance:` (integer) - default 150 - How far, in pixels, the swell reaches from the pointer.
- `label:` (string) - default "Application dock" - The dock's accessible name.
- `magnification:` (float) - default 2.0 - How many times its width the item right under the pointer grows to.
- `panel_height:` (integer) - default 64 - The panel's height in pixels, and the dock's at rest.
- `spring:` (any) - one of gentle|snappy|bouncy, default {"stiffness" => 150, "damping" => 12, "mass" => 0.1} - The spring: a token (gentle, snappy, bouncy), or its own numbers as { stiffness:, damping:, mass: } (stiffness and mass above 0, damping 0 or more, mass 1 when left out).
Slots: items (One dock item: label: (its name, shown above it on hover or focus), href: (a link; omitted, a button), and the icon as the block.; many; with_item yields NOTHING to the block - no |param|, write content directly; with_item REQUIRES a content block (the item's icon)).
- PART `motion-primitives-dock` - The sideways scroller holding the panel, as tall as the panel until it is in use | vars: --motion-primitives-dock-panel (the panel's height); --motion-primitives-dock-height (the dock's height while it is in use, or on its way back)
- PART `motion-primitives-dock-item` - One round link or button that swells toward the pointer
- PART `motion-primitives-dock-icon` - The item's icon
- PART `motion-primitives-dock-label` - The item's name above it, shown on hover or keyboard focus
- WIRING root: `community--motion-primitives-dock` registers; values rest, raised, spring
- RULE: Each with_item is one control: label: is its accessible name and the text shown above it; href: makes it a link, without one it is a button. The block is its icon, a poetry_icon.
- RULE: The dock grows upward while it is in use: place it at the bottom of a box with room above it, or give its box a height (h-32), so what is around it does not move.
