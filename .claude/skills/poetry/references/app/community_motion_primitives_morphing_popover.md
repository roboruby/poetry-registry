# community_motion_primitives_morphing_popover - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_morphing_popover (`motion_primitives_morphing_popover`)

Class: Community::MotionPrimitivesMorphingPopover::Component - BEM block `community-motion_primitives_morphing_popover`.
Content block REQUIRED (the popover's panel) - a blockless call raises.
Slot REQUIRED: with_trigger (the control that opens the popover) - a call without it raises.
- `content_class:` (string) - Classes merged onto the panel, such as its size (w-80 h-48) or p-0 for content that pads itself.
- `label:` (string) - The panel's accessible name; the trigger's text names it when blank.
- `open:` (boolean) - default false - Renders the popover already open (the original's defaultOpen).
Slots: trigger (The control that opens the popover - a composed Button (keywords are Button props), wired for you (aria-expanded, aria-controls); compose: true yields the wiring for your own control.; takes poetry_button props, not a block; with_trigger yields NOTHING to the block - no |param|, write content directly).
- PART `motion-primitives-morphing-popover` - The root: centres the panel over the trigger | states: data-open (open); data-closed (closed)
- PART `motion-primitives-morphing-popover-trigger` - Holds the trigger; hidden while the panel covers it | states: data-open (open or shrinking back); data-closed (closed)
- PART `motion-primitives-morphing-popover-content` - The panel (role=dialog) that grows out of the trigger | states: data-open (open or shrinking back); data-closed (closed)
- PART `motion-primitives-morphing-popover-label` - shared(:label): a piece of the trigger and one of the panel that travels between them
- WIRING root: `community--motion-primitives-morphing-popover` registers
- WIRING trigger: `community--motion-primitives-morphing-popover` targets trigger
- WIRING control: `community--motion-primitives-morphing-popover` actions open on click; targets control
- WIRING content: `community--motion-primitives-morphing-popover` targets content
- RULE: with_trigger(compose: true) { |wiring| ... } composes YOUR control as the trigger: the block is yielded the trigger wiring (the Stimulus behavior the overlay needs; poppers add id/aria and their trigger slot, modals hand only the open action) - splat it onto a wiring-free control (poetry_sidebar_menu_button, a plain tag); without compose: the classic composed Button renders.
- RULE: with_trigger takes Button props and opens the popover; the content block is the panel, centred over the trigger.
- RULE: Size the panel with content_class: (w-80 h-48 p-0 ...); close it from inside with any control wired to community--motion-primitives-morphing-popover#close.
- RULE: Splat **popover.shared(:label) on a piece of the trigger and on one of the panel (a placeholder): it travels from one to the other as the panel opens and closes.
