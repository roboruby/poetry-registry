# community_cult_ui_popover_form - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_popover_form (`cult_ui_popover_form`)

Class: Community::CultUiPopoverForm::Component - BEM block `community-cult_ui_popover_form`.
- `height:` (integer) - default 192 - The open panel's height in pixels.
- `open:` (boolean) - default false - Renders the panel open.
- `show_close_button:` (boolean) - default false - Draws a chevron in a notch at the panel's top centre that closes it; hidden in success.
- `submit_shortcut:` (boolean) - default false - Cmd/Ctrl+Enter sends the form while it is open.
- `success_description:` (string) - The default success's line; "Thank you for your submission" when blank.
- `success_title:` (string) - The default success's heading; "Success" when blank.
- `title:` (string) - The trigger's words, which name the panel too; "Feedback" when blank.
- `url:` (string) - Where the form posts; without it nothing is posted and success shows 1.5 s after a send.
- `width:` (integer) - default 364 - The open panel's width in pixels, up to its container's.
Slots: success (Replaces the default success (the check, success_title: and success_description:).).
- PART `cult-ui-popover-form` - The root: the original's 300 px box, centring the trigger | states: data-open=true|false (always - open:, then the controller); data-state=idle|loading|success (always - idle, loading while sending, success after (controller-set))
- PART `cult-ui-popover-form-anchor` - The trigger's box, which the surface is centred on
- PART `cult-ui-popover-form-trigger` - The button that opens the panel; hidden while it is open
- PART `cult-ui-popover-form-surface` - The box that grows from the trigger's size to the panel's (role=dialog)
- PART `cult-ui-popover-form-face` - The trigger's look inside the surface, fading as the panel takes over
- PART `cult-ui-popover-form-title` - The trigger's words inside the surface, moving to the panel's top left
- PART `cult-ui-popover-form-panel` - The panel's look: muted, ringed, clipping the stage
- PART `cult-ui-popover-form-stage` - The panel's content at its open size, scaled with the surface
- PART `cult-ui-popover-form-notch` - The notch at the panel's top centre that holds the close chevron
- PART `cult-ui-popover-form-notch-shape` - The notch's drawing
- PART `cult-ui-popover-form-close` - The chevron button that closes the panel
- PART `cult-ui-popover-form-views` - Stacks the form and the success in one cell
- PART `cult-ui-popover-form-content` - The form's bordered card; it leaves when success comes
- PART `cult-ui-popover-form-form` - The form, a full-height column around the block
- PART `cult-ui-popover-form-success` - The success view (role=status)
- PART `cult-ui-popover-form-check` - The default success's check
- PART `cult-ui-popover-form-success-title` - The default success's heading
- PART `cult-ui-popover-form-success-description` - The default success's line
- PART `cult-ui-popover-form-submit` - submit_button: the gradient send button
- PART `cult-ui-popover-form-submit-label` - The send button's words, leaving downward while sending
- PART `cult-ui-popover-form-spinner` - The send button's loader, arriving from above while sending
- PART `cult-ui-popover-form-separator` - separator: the dashed line
- PART `cult-ui-popover-form-cut-out-left` - cut_outs: the notch at the line's left end
- PART `cult-ui-popover-form-cut-out-right` - cut_outs: the notch at the line's right end
- WIRING root: `community--cult-ui-popover-form` registers; values open, width, height, post, shortcut; actions command on command, morphed on turbo:morph-element
- WIRING trigger: `community--cult-ui-popover-form` actions open on click; targets trigger
- WIRING surface: `community--cult-ui-popover-form` targets surface
- WIRING stage: `community--cult-ui-popover-form` targets stage
- WIRING form: `community--cult-ui-popover-form` actions submit on submit, posted on turbo:submit-end; targets form
- WIRING close: `community--cult-ui-popover-form` actions close on click
- RULE: The block is the form's content (the host's fields); call popover.submit_button(text:), popover.separator and popover.cut_outs on the yielded component for the original's parts.
- RULE: url: is where the form posts; success shows once the post succeeds. Without url: nothing is posted and success shows 1.5 s after the send. The surface closes and the form resets 1.8 s after success.
- RULE: Mark a field required for the browser to refuse an empty send, and autofocus for it to take focus on open. submit_shortcut: true sends on Cmd/Ctrl+Enter while open.
- RULE: Give it an id: to drive it from a button: poetry_button(command: "--toggle", commandfor: id); "--open", "--close", and "--scheme" with value: light|dark|system.
