# community_motion_primitives_dialog - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_dialog (`motion_primitives_dialog`)

Class: Community::MotionPrimitivesDialog::Component - BEM block `community-motion_primitives_dialog`.
- `duration:` (integer) - The entrance and exit length in milliseconds (200 when unset).
- `easing:` (string) - Any CSS easing for the entrance, such as ease-in-out or a cubic-bezier() (ease-out when unset).
- `scale:` (float) - The scale the panel grows from, 0 to 1 (0.9 when unset).
- PART `motion-primitives-dialog` - The scope around the dialogs it treats; the dialogs keep their own data-slot names
- RULE: Wrap a poetry_dialog (or several) in the block: the treatment applies to every dialog inside, and the dialog's slots and options stay Poetry's.
- RULE: duration:, scale: and easing: tune the entrance the way the original's transition and variants props do; leave them for the original's 200 ms ease-out from 0.9.
