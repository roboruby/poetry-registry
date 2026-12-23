# community_cult_ui_border_beam_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_border_beam_button (`cult_ui_border_beam_button`)

Class: Community::CultUiBorderBeamButton::Component - BEM block `community-cult_ui_border_beam_button`.
- `active:` (boolean) - default true - Renders the beam on; false renders it off until a command starts it.
- `beam_size:` (symbol) - one of sm|md|line, default "sm" - The beam: :sm a tight glow, :md a fuller one, :line a glow running along the bottom edge.
- `brightness:` (float) - The beam's brightness filter (1.3 when unset).
- `button_class:` (string) - Classes for the button.
- `color_variant:` (symbol) - one of colorful|mono|ocean|sunset, default "colorful" - The palette: :colorful, :ocean, :sunset or :mono.
- `disabled:` (boolean) - default false - Disables the button.
- `duration:` (float) - Seconds per turn (sm, md) or per run along the edge (line).
- `href:` (string) - Renders the button as a link to this address.
- `hue_range:` (float) - Degrees the hue sways either way (30 when unset; line caps it at 13).
- `label:` (string) - The accessible name, for a button whose content is not text.
- `saturation:` (float) - The beam's saturation filter (the size's own when unset).
- `size:` (symbol) - default "default" - Poetry's button size; the icon sizes need label:.
- `static_colors:` (boolean) - default false - Stops the hue sway (mono never sways).
- `strength:` (float) - Scales the whole beam, from 0 to 1.
- `theme:` (symbol) - one of auto|dark|light, default "auto" - The beam's light or dark strength; :auto follows the page's dark class.
- `type:` (symbol) - default "button" - The native button type.
- `variant:` (symbol) - default "default" - Poetry's button variant.
- PART `cult-ui-border-beam-button` - The wrapper: the beam's state and the command target | states: data-beam-size=sm|md|line (always - beam_size:); data-color=colorful|mono|ocean|sunset (always - color_variant:); data-theme=auto|dark|light (always - theme:); data-static=true|false (always - static_colors:, or mono); data-active=true|false (always - active:, then each command); data-fading (while the beam fades out); data-paused (while the wrapper is off screen)
- PART `cult-ui-border-beam-button-beam` - The frame inside the button: the inner glow (::before) and the stroke (::after)
- PART `cult-ui-border-beam-button-bloom` - The blurred bloom over the stroke
- WIRING root: `community--cult-ui-border-beam-button` registers; actions command on command
- RULE: The block is the button's content; an icon-only size (size: :"icon-sm") needs label: for its accessible name.
- RULE: Start and stop the beam with a command button (commandfor: the wrapper's id, command: "--toggle"), never by re-rendering it.
- RULE: variant:, size:, type:, href:, disabled:, label: and every other keyword (data:, aria:, command:) go to the button; id:, class: and style: go to the wrapper.
