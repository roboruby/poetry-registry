# community_cult_ui_border_beam_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_border_beam_input (`cult_ui_border_beam_input`)

Class: Community::CultUiBorderBeamInput::Component - BEM block `community-cult_ui_border_beam_input`.
- `active:` (boolean) - default true - Renders the beam on; false renders it off.
- `beam_size:` (symbol) - one of sm|md|line, default "line" - The beam: :line a glow running along the bottom edge, :sm a tight glow, :md a fuller one.
- `brightness:` (float) - The beam's brightness filter (1.3 when unset).
- `color_variant:` (symbol) - one of colorful|mono|ocean|sunset, default "colorful" - The palette: :colorful, :ocean, :sunset or :mono.
- `disabled:` (boolean) - default false - Disables the input (no block).
- `duration:` (float) - Seconds per run along the edge (per turn for sm and md).
- `hue_range:` (float) - Degrees the hue sways either way (30 when unset; line caps it at 13).
- `input_class:` (string) - Classes for the input (no block) or the input group (a block).
- `invalid:` (boolean) - default false - Marks the input aria-invalid (no block).
- `name:` (string) - The input's param name (no block).
- `pill:` (boolean) - default false - A fully rounded field, h-9.
- `placeholder:` (string) - The input's placeholder (no block).
- `saturation:` (float) - The beam's saturation filter (the size's own when unset).
- `static_colors:` (boolean) - default false - Stops the hue sway (mono never sways).
- `strength:` (float) - Scales the whole beam, from 0 to 1.
- `theme:` (symbol) - one of auto|dark|light, default "auto" - The beam's light or dark strength; :auto follows the page's dark class.
- `type:` (string) - default "text" - The input's native type (no block).
- `value:` (string) - The input's value (no block).
- PART `cult-ui-border-beam-input` - The wrapper: the beam's state, as wide as the control | states: data-beam-size=sm|md|line (always - beam_size:); data-color=colorful|mono|ocean|sunset (always - color_variant:); data-theme=auto|dark|light (always - theme:); data-static=true|false (always - static_colors:, or mono); data-active=true|false (always - active:); data-pill=true|false (always - pill:)
- PART `cult-ui-border-beam-input-beam` - The frame over the control's box: the inner glow (::before) and the stroke (::after)
- PART `cult-ui-border-beam-input-bloom` - The blurred bloom over the stroke
- RULE: No block draws the beam round a Poetry input; type:, name:, value:, placeholder:, disabled:, invalid: and every other keyword (id:, aria:, data:) go to the input, class: to the wrapper.
- RULE: A block draws it round a Poetry input group: put poetry_input_group_addon and poetry_input_group_input in it, never a plain poetry_input.
- RULE: The control still needs its label; use poetry_label (sr-only is fine).
