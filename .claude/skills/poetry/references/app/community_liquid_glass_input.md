# community_liquid_glass_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_input (`liquid_glass_input`)

Class: Community::LiquidGlassInput::Component - BEM block `community-liquid_glass_input`.
- `material:` (symbol) - one of clear|tinted, default "clear", required - :clear frosts and bends what is behind; :tinted is painted in the field's own bg-* class.
- `size:` (symbol) - one of sm|md|lg, default "md", required - :sm, :md or :lg: 32, 40 or 48 px tall.
- `blur:` (float) - default 3.5 - Clear glass: how much the backdrop is frosted, in px like CSS blur().
- `clear_label:` (string) - default "Clear" - The clear button's accessible name, in the page's language.
- `clearable:` (boolean) - default true - A clear button that pinches off the field's end as a droplet while there is text.
- `disabled:` (boolean) - default false - Disables the input; the field fades and the clear button stays in.
- `end:` (any) - Inside the glass, after the text and before the clear button: text such as .com, or a poetry_icon.
- `input_class:` (string) - Classes for the native input inside.
- `name:` (string) - The submitted param name.
- `optics:` (any) - Fine tuning, the original's GlassOptics with snake_case keys (border_alpha:, shadow:, dark: { tint_color: } ...), merged over the field's own.
- `placeholder:` (string) - Native placeholder text: not a substitute for a label.
- `shake:` (boolean) - default true - Shakes when the value fails its check; inside a poetry_field the whole field shakes.
- `start:` (any) - Inside the glass, before the text: text such as https://, or a poetry_icon. Not part of the value.
- `tint:` (float) - default 0.74 - Clear glass: how much tint covers the backdrop, 0 to 1.
- `type:` (string) - default "text" - The input's native type (text, email, url, search, ...).
- `value:` (string) - The value it starts with; with one, the clear button is out from the first paint.
Slots: errors (A message, as the block: match: is the validity flag it answers (:value_missing, :type_mismatch, :pattern_mismatch, ...), true for the field marked invalid by the server, or nil for any failed check; hide_after: is how long its pill stays in ms (2000; 0 keeps it while the value is wrong); class: goes on the pill.; many; with_error yields NOTHING to the block - no |param|, write content directly).
- PART `liquid-glass-input` - The field: Poetry's input group as the glass's host | states: data-material=clear|tinted (always - material:); data-size=sm|md|lg (always - size:); data-droplet=apart|merged (clearable - apart while there is text to clear (controller-written after the first paint), else merged); data-liquid-glass-ready (once the glass's first frame is drawn); data-liquid-glass-tone=light|dark (clear glass, once measured: the colour it ends up)
- PART `liquid-glass-input-room` - The room the droplet takes from the text while it is out
- PART `liquid-glass-input-clear` - The clear button, riding in the droplet at the field's end
- PART `liquid-glass-input-cross` - The clear button's cross, which comes in out of a blur
- PART `liquid-glass-input-errors` - The messages, laid under the field; they take no room
- PART `liquid-glass-input-error` - One message: its validity flag and its stay | states: data-match (the validity flag it answers (valueMissing ...), true, or empty for any); data-shown (while its pill is in (controller-written))
- PART `liquid-glass-input-message` - The message for screen readers, there while the value fails its check
- PART `liquid-glass-input-pills` - Where the pills lie, one over the other
- PART `liquid-glass-input-pill` - The message's pill, cloned from its template on each failed check
- WIRING root: `community--liquid-glass-input` registers; values shake; actions press on mousedown, morphed on turbo:morph-element
- WIRING input: `community--liquid-glass-input` actions changed on input, failed on invalid; targets input
- WIRING clear: `community--liquid-glass-input` actions clear on click; targets clear
- WIRING error: `community--liquid-glass-input` targets error
- RULE: class: sizes the glass (w-72 unless a w-* class is given); every other keyword, id: and aria: included, goes to the input: spread a poetry_field's control_attributes into it.
- RULE: start: and end: are short content inside the glass beside the text (text such as https:// or a poetry_icon).
- RULE: Messages are input.with_error(match: :value_missing) { ... }, one per validity flag; they show when a submit fails that check, never a bare red line.
- RULE: It is clear glass: put it over something to bend (a picture, colour, a grid), not on a flat card.
