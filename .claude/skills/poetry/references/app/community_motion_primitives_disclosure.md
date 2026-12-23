# community_motion_primitives_disclosure - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_disclosure (`motion_primitives_disclosure`)

Class: Community::MotionPrimitivesDisclosure::Component - BEM block `community-motion_primitives_disclosure`.
Content block REQUIRED (the disclosed panel body) - a blockless call raises.
Slot REQUIRED: with_trigger (the control that opens and closes the panel) - a call without it raises.
- `content_class:` (string) - Classes for the panel, merged over the height and opacity animation - e.g. data-starting-style:translate-y-2 for a slide, or duration-200 for a faster transition.
- `open:` (boolean) - default false - Server-renders the panel open; the trigger toggles it.
Slots: trigger (The trigger's content - text or markup - rendered inside a button wired to toggle the panel; class: styles that button.; with_trigger yields NOTHING to the block - no |param|, write content directly).
- PART `motion-primitives-disclosure` - The root - a Poetry Collapsible | states: data-open (the panel is open); data-closed (the panel is closed)
- PART `motion-primitives-disclosure-trigger` - The button around the trigger's content - mirrors aria-expanded
- RULE: with_trigger { ... } takes your trigger's content (text or markup) and class:; it renders as a full-reset button wired to toggle the panel.
- RULE: The content block is the panel; pad it inside (pb-3), never with margins on the panel itself.
- RULE: open: server-renders the panel open. Extra entry/exit effects go on content_class: as data-starting-style:/data-ending-style: classes (with the property added to the transition).
