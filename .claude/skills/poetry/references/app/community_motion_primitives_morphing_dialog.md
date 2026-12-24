# community_motion_primitives_morphing_dialog - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_morphing_dialog (`motion_primitives_morphing_dialog`)

Class: Community::MotionPrimitivesMorphingDialog::Component - BEM block `community-motion_primitives_morphing_dialog`.
Content block REQUIRED (the dialog panel) - a blockless call raises.
Slot REQUIRED: with_trigger (the card that opens the dialog) - a call without it raises.
- `close_button_class:` (string) - Classes merged onto the close button (for a light X over an image, say).
- `content_class:` (string) - Classes merged onto the panel (a bordered card 500 px wide from sm by default).
- `duration:` (float) - default 0.25 - Seconds the morph takes, each way; with spring:, the backdrop's fade.
- `label:` (string) - required - The dialog's accessible name, announced when it opens.
- `show_close_button:` (boolean) - default true - Renders the X in the panel's top right corner.
- `spring:` (any) - one of gentle|snappy|bouncy, default nil - The spring: a token (gentle, snappy, bouncy), or its own numbers as { stiffness:, damping:, mass: } (stiffness and mass above 0, damping 0 or more, mass 1 when left out).
Slots: trigger (The card that opens the dialog: a <button> holding the block, wired for you (aria-haspopup, aria-expanded, aria-controls). class: merges onto the card frame, style: is passed through.; with_trigger yields NOTHING to the block - no |param|, write content directly).
- PART `motion-primitives-morphing-dialog` - The root: no box of its own, it holds the trigger and the dialog | states: data-open (the dialog is open); data-closed (the dialog is closed)
- PART `motion-primitives-morphing-dialog-trigger` - The card <button> the panel grows out of; hidden in place while the dialog is open | states: data-open (the dialog is open); data-closed (the dialog is closed)
- PART `motion-primitives-morphing-dialog-content` - The modal <dialog>, a viewport-filling frame that centers the panel over a blurred backdrop | states: data-open (open); data-closed (closed)
- PART `motion-primitives-morphing-dialog-panel` - The panel the trigger morphs into; content_class styles it
- PART `motion-primitives-morphing-dialog-close` - The X in the panel's top right corner
- PART `motion-primitives-morphing-dialog-image` - shared(:image): an image that travels between card and panel
- PART `motion-primitives-morphing-dialog-title` - shared(:title): the title that travels between card and panel
- PART `motion-primitives-morphing-dialog-subtitle` - shared(:subtitle): the subtitle that travels between card and panel
- PART `motion-primitives-morphing-dialog-description` - shared(:description): panel text that fades and rises in as the panel opens and back out as it closes
- WIRING root: `community--motion-primitives-morphing-dialog` registers; values duration, spring (if)
- WIRING trigger: `community--motion-primitives-morphing-dialog` actions open on click; targets trigger
- WIRING content: `community--motion-primitives-morphing-dialog` actions dismiss on cancel, outside on pointerdown, closed on close; targets content
- WIRING panel: `community--motion-primitives-morphing-dialog` targets panel
- WIRING close: `community--motion-primitives-morphing-dialog` actions close on click
- RULE: label: is the dialog's accessible name; with_trigger is the card that opens it (a <button>: keep interactive controls out of it).
- RULE: Mark the pieces that travel with **dialog.shared(:image), (:title), (:subtitle): the same name in the trigger and the panel morphs one into the other. shared(:description) fades and rises in with the panel and leaves the same way.
- RULE: The content block is the panel; leave its top right corner to the close button.
