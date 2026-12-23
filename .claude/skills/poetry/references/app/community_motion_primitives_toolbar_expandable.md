# community_motion_primitives_toolbar_expandable - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_toolbar_expandable (`motion_primitives_toolbar_expandable`)

Class: Community::MotionPrimitivesToolbarExpandable::Component - BEM block `community-motion_primitives_toolbar_expandable`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `active:` (string) - The label of the item rendered open; blank renders the toolbar closed.
Slots: items (One toolbar button: label: (its accessible name), icon: (a lucide name); the block is the panel it opens.; many; with_item yields NOTHING to the block - no |param|, write content directly; with_item keywords: label:, icon: ONLY).
- PART `motion-primitives-toolbar-expandable` - The bordered toolbar: the panel above, the button row below | states: data-open (a panel is showing); data-closed (only the buttons show)
- PART `motion-primitives-toolbar-expandable-panel` - The clipping panel whose height eases open and shut | states: data-ending-style (shrinking shut (fades out))
- PART `motion-primitives-toolbar-expandable-inner` - The padded box the panel measures
- PART `motion-primitives-toolbar-expandable-content` - One item's panel content; only the active one shows
- PART `motion-primitives-toolbar-expandable-menu` - The row of icon buttons
- WIRING root: `community--motion-primitives-toolbar-expandable` registers
- WIRING panel: `community--motion-primitives-toolbar-expandable` targets panel
- WIRING inner: `community--motion-primitives-toolbar-expandable` targets inner
- WIRING content: `community--motion-primitives-toolbar-expandable` targets content
- WIRING trigger: `community--motion-primitives-toolbar-expandable` actions toggle on click; targets trigger
- RULE: Each with_item takes label: (the button's accessible name), icon: (a lucide name) and a block, the panel shown above the toolbar while that button is active.
- RULE: active: names the item (its label) the server renders open; the toolbar is closed otherwise.
- RULE: Position the toolbar with class: (absolute bottom-8, fixed, ...); the panel always matches the button row's width.
