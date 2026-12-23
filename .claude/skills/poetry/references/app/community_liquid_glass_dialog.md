# community_liquid_glass_dialog - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_dialog (`liquid_glass_dialog`)

Class: Community::LiquidGlassDialog::Component - BEM block `community-liquid_glass_dialog`.
Slot REQUIRED: with_title (the dialog's accessible name) - a call without it raises.
- `alert:` (boolean) - default false - An alert dialog, for a question that must be answered: a press outside does not close it, the pane is narrower (20rem) and focus starts on its first answer.
- `blur:` (float) - default 10.25 - The pane's glass: how much the page is frosted, in px like CSS blur().
- `content_class:` (string) - Classes for the pane, the <dialog> (a width, a maximum height, other padding).
- `dim:` (float) - default 0.3 - How dark the page goes behind the pane, 0 to 1; 0 leaves it as it is.
- `dismissible:` (boolean) - default true - A press outside closes the dialog (Escape always does). An alert is never closed by a press outside.
- `open:` (boolean) - default false - Opens the dialog when the page arrives with it (Poetry's open:, the server's word).
- `optics:` (any) - Fine tuning of the pane's glass, the original's GlassOptics with snake_case keys, merged over the pane's own (a line colour or opacity applies to dark glass too).
- `stack:` (boolean) - true stacks the answers always, false keeps three in a row; unset, three stack and two that do not fit side by side wrap.
- `tint:` (float) - default 0.6 - The pane's glass: how much tint covers the page, 0 to 1 (white on a light page, black on a dark one).
Slots: trigger (The button that opens the dialog: a liquid glass button, with its options (material:, size:, icon:, icon_position:, tint:, pull:, class:) and its label as the block. compose: true yields the dialog's wiring to the block instead, for a control of your own.; with_trigger yields NOTHING to the block - no |param|, write content directly), icon (An icon over the title, at its leading edge: the app's mark or a symbol of the question.), title (Names the dialog (an h2): what happened, in two lines at most.), description (Says what the title cannot, in short whole sentences (required for an alert).), closes (An answer that closes the dialog, at the end of the pane: Cancel first, the main answer last. variant: :quiet (the default), :solid (the main answer) or :destructive; value: is the <dialog>'s returnValue once it closes; submit: "<form id>" makes it that form's submit button instead. Other keywords go to Poetry's button.; many; with_close yields NOTHING to the block - no |param|, write content directly).
- PART `liquid-glass-dialog` - The root, around Poetry's dialog: the trigger and the pane | states: data-alert (alert: true); data-stack (the answers stack (three, or stack: true))
- PART `liquid-glass-dialog-shadow` - The pane's deeper shadow, under the glass
- PART `liquid-glass-dialog-icon` - The icon over the title
- PART `liquid-glass-dialog-close` - An answer: Poetry's button, a capsule that closes the dialog
- WIRING root: `community--liquid-glass-dialog` registers
- RULE: The trigger is a liquid glass button: dialog.with_trigger(size:, icon:, icon_position:) { "Label" }; with_trigger(compose: true) { |wiring| ... } opens it from a control of your own.
- RULE: with_title is required; with_description too when alert: true. The block is the pane's content (a form, a checkbox).
- RULE: Answers are with_close, written in a row's order, Cancel first: variant: :solid for the main one, :destructive for one that destroys what the visitor did not set out to destroy. An alert takes exactly two.
- RULE: A form in the pane is <form method="dialog" id="..."> (it closes the pane once valid) or a form that posts through Turbo (a successful submit closes it); the answer that submits it passes submit: "<form id>".
