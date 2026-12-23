# community_cult_ui_morph_surface - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_morph_surface (`cult_ui_morph_surface`)

Class: Community::CultUiMorphSurface::Component - BEM block `community-cult_ui_morph_surface`.
- `animation_speed:` (float) - default 1.0 - Divides every spring's stiffness: 2 is slower, 0.5 quicker.
- `collapsed_height:` (integer) - default 44 - The bar's height in pixels.
- `collapsed_width:` (any) - default 360 - The bar's width in pixels, or "auto" for its content's.
- `content_class:` (string) - Classes for the form.
- `expanded_height:` (integer) - default 200 - The open form's height in pixels; the root takes it too.
- `expanded_width:` (integer) - default 360 - The open form's width in pixels; the root takes it too, up to its container's.
- `name:` (string) - default "message" - The field's param key.
- `open:` (boolean) - default false - Renders the surface open.
- `placeholder:` (string) - The field's hint; "What's on your mind?" when blank.
- `title:` (string) - The words beside the dot; "Morph Surface" when blank.
- `trigger_class:` (string) - Classes for the trigger.
- `trigger_label:` (string) - The trigger's words, also the form's label; "Feedback" when blank.
- `url:` (string) - Where the form posts the field; without it nothing is posted and the check shows at once.
Slots: trigger_icon (An icon before the trigger's label (poetry_icon, size-4).).
- PART `cult-ui-morph-surface` - The root: the open size's box, with the bar at its foot | states: data-open=true|false (always - open:, then the controller); data-success=true|false (always - true for 1.5 s after a send (controller-set))
- PART `cult-ui-morph-surface-panel` - The surface that morphs between the bar and the form; a click opens it
- PART `cult-ui-morph-surface-dock` - The bar's row at the surface's foot; inert while open, under the form
- PART `cult-ui-morph-surface-row` - The dot and title beside the trigger
- PART `cult-ui-morph-surface-brand` - The dot and the title
- PART `cult-ui-morph-surface-dot` - The bar's 20 px dot, hidden while open; the check shows in it
- PART `cult-ui-morph-surface-check` - The check that springs into the dot after a send
- PART `cult-ui-morph-surface-title` - The words beside the dot
- PART `cult-ui-morph-surface-trigger` - The button that opens the surface
- PART `cult-ui-morph-surface-trigger-icon` - The trigger_icon slot's box
- PART `cult-ui-morph-surface-trigger-label` - The trigger's words
- PART `cult-ui-morph-surface-form` - The form, the open size, at the surface's foot
- PART `cult-ui-morph-surface-content` - The form's content: it fades in and out with the surface
- PART `cult-ui-morph-surface-header` - The label beside the send button
- PART `cult-ui-morph-surface-label` - The field's label: the trigger's words
- PART `cult-ui-morph-surface-submit` - The send button, drawn as two key caps
- PART `cult-ui-morph-surface-kbd` - One key cap
- PART `cult-ui-morph-surface-field` - The textarea, required
- PART `cult-ui-morph-surface-form-dot` - The form's 8 px dot, which the bar's dot travels to
- WIRING root: `community--cult-ui-morph-surface` registers; values open, speed, post; actions command on command, morphed on turbo:morph-element
- WIRING panel: `community--cult-ui-morph-surface` actions open on click; targets panel
- WIRING dock: `community--cult-ui-morph-surface` targets dock
- WIRING dot: `community--cult-ui-morph-surface` targets dot
- WIRING trigger: `community--cult-ui-morph-surface` targets trigger
- WIRING form: `community--cult-ui-morph-surface` actions submit on submit, posted on turbo:submit-end; targets form
- WIRING field: `community--cult-ui-morph-surface` actions keydown on keydown; targets field
- WIRING submit: `community--cult-ui-morph-surface` targets submit
- WIRING form_dot: `community--cult-ui-morph-surface` targets formDot
- RULE: url: is where the form posts the field (named name:, "message"); the surface shows its check once the post succeeds. Without url: nothing is posted and the check shows at once.
- RULE: A send dispatches community--cult-ui-morph-surface:submit with detail.message, cancelable; :open, :close and :success follow. Cmd+Enter in the field sends.
- RULE: Give it an id: to drive it from a button: poetry_button(command: "--toggle", commandfor: id); "--open" and "--close" too. The controller writes aria-expanded on those buttons.
- RULE: collapsed_width: takes a number of pixels or "auto" (the bar's own width); the other sizes are pixels.
