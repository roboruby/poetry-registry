# community_motion_primitives_dock - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_dock (`motion_primitives_dock`)

Class: Community::MotionPrimitivesDock::Component - BEM block `community-motion_primitives_dock`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `animate:` (boolean) - default true - Turns the swell off; the dock renders the same at rest.
- `distance:` (integer) - default 150 - How far, in pixels, the swell reaches from the pointer.
- `label:` (string) - default "Application dock" - The dock's accessible name.
- `magnification:` (float) - default 1.5 - The scale of the item right under the pointer.
- `spring:` (symbol) - one of gentle|snappy|bouncy, default "snappy" - The spring the items follow: gentle, snappy or bouncy.
Slots: items (One dock item: label: (its name, shown above it on hover or focus), href: (a link; omitted, a button), and the icon as the block.; many; with_item yields NOTHING to the block - no |param|, write content directly; with_item REQUIRES a content block (the item's icon)).
- PART `motion-primitives-dock` - The sideways scroller holding the panel, with room above it for the swell
- PART `motion-primitives-dock-item` - One round link or button that swells toward the pointer
- PART `motion-primitives-dock-icon` - The item's icon
- PART `motion-primitives-dock-label` - The item's name above it, shown on hover or keyboard focus
- RULE: Each with_item is one control: label: is its accessible name and the text shown above it; href: makes it a link, without one it is a button. The block is its icon, a poetry_icon.
- RULE: Leave room above the dock for the swell and the label; the dock keeps 3rem of its own.
