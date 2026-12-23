# community_magicui_orbiting_circles - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_orbiting_circles (`magicui_orbiting_circles`)

Class: Community::MagicuiOrbitingCircles::Component - BEM block `community-magicui_orbiting_circles`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `duration:` (float) - default 20 - Seconds for one lap at speed 1.
- `icon_size:` (integer) - default 30 - Each item's width and height in pixels.
- `path:` (boolean) - default true - Draws the faint ring the items travel on.
- `radius:` (integer) - default 160 - The ring's radius in pixels.
- `reverse:` (boolean) - default false - Travels counterclockwise.
- `speed:` (float) - default 1 - Divides the duration: 2 makes the lap twice as fast.
Slots: items (One traveller on the ring: an icon, a logo or an avatar, as the block. Items space evenly around the ring in the order they are declared.; many; with_item yields NOTHING to the block - no |param|, write content directly; with_item REQUIRES a content block (the orbiting content)).
- PART `magicui-orbiting-circles` - The root, covering its positioned container and centering the ring on it
- PART `magicui-orbiting-circles-path` - The decorative SVG ring at the orbit's radius (path: true)
- PART `magicui-orbiting-circles-item` - One round traveller on the ring, holding an item's content | vars: --orbit-angle (the item's starting angle on the ring); --orbit-radius (the ring's radius); --orbit-duration (seconds for one lap); --orbit-icon-size (the item's width and height)
- RULE: Render it inside a positioned container that sets the height (relative flex items-center justify-center, overflow-hidden when the ring is wider than the space); class: "relative h-96" gives one orbit its own stage.
- RULE: Each with_item block is one traveller sized by icon_size:; keep the items decorative, or give each its own accessible name, since they never stop moving except under reduced motion.
