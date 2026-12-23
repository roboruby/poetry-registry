# community_kibo_ui_dialog_stack - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_dialog_stack (`kibo_ui_dialog_stack`)

Class: Community::KiboUiDialogStack::Component - BEM block `community-kibo_ui_dialog_stack`.
Slot REQUIRED: with_panel (at least one panel) - a call without it raises.
- `clickable:` (boolean) - default false - A click on a panel behind the active one goes back to it.
- `index:` (integer) - default 0 - The panel that shows in full, counting from 0.
- `offset:` (integer) - default 10 - How far each panel behind sits above the one in front, in pixels.
- `open:` (boolean) - default false - Opens the stack when the page arrives, and follows a render that changes it.
Slots: trigger (The control that opens the stack: a Button (keywords are Button props), wired for you.; takes poetry_button props, not a block; with_trigger yields NOTHING to the block - no |param|, write content directly), panels (One dialog: title: (its heading and the dialog's name while it shows), description: (muted copy under it); the block is its footer.; many; with_panel yields NOTHING to the block - no |param|, write content directly).
- PART `kibo-ui-dialog-stack` - The root around the trigger and the dialog | states: data-clickable (set when a panel behind can be clicked to go back to it)
- PART `kibo-ui-dialog-stack-dialog` - The native <dialog>: the window-wide surface whose backdrop dims the page
- PART `kibo-ui-dialog-stack-body` - The centred column the panels sit in, at most 32rem wide
- PART `kibo-ui-dialog-stack-panel` - One dialog's card | states: data-position=before|active|after (always - where the panel is against the active one)
- PART `kibo-ui-dialog-stack-panel-body` - A panel's words and footer; inert and clear while it is not active
- PART `kibo-ui-dialog-stack-header` - A panel's title and description
- PART `kibo-ui-dialog-stack-title` - A panel's heading
- PART `kibo-ui-dialog-stack-description` - A panel's muted copy
- PART `kibo-ui-dialog-stack-footer` - A panel's action row
- WIRING root: `community--kibo-ui-dialog-stack` registers; values open, index, clickable, offset
- WIRING trigger: `community--kibo-ui-dialog-stack` actions show on click; targets trigger
- WIRING dialog: `community--kibo-ui-dialog-stack` actions cancel on cancel, closed on close, backdrop on click; targets dialog
- WIRING panel: `community--kibo-ui-dialog-stack` actions pick on click; targets panel
- WIRING next: `community--kibo-ui-dialog-stack` actions next on click
- WIRING previous: `community--kibo-ui-dialog-stack` actions previous on click
- RULE: with_trigger takes Button props and opens the stack; with_panel(title:, description:) is one dialog, in order, and its block is the footer.
- RULE: In a panel's footer put stack.previous_button and stack.next_button (the first panel has no previous, the last no next); both take the words as text and Button props as keywords.
- RULE: open: opens the stack when the page arrives, index: names the panel that shows, clickable: lets a click on a panel behind go back to it, offset: is each step's height in pixels.
- RULE: Listen for community--kibo-ui-dialog-stack:change (detail { open, index }) to act on a person's move.
