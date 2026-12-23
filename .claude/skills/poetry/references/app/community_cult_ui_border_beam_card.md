# community_cult_ui_border_beam_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_border_beam_card (`cult_ui_border_beam_card`)

Class: Community::CultUiBorderBeamCard::Component - BEM block `community-cult_ui_border_beam_card`.
- `active:` (boolean) - default true - Renders the beam on; false renders it off.
- `beam_size:` (symbol) - one of sm|md|line, default "md" - The beam: :sm a tight glow, :md a fuller one, :line a glow running along the bottom edge.
- `brightness:` (float) - The beam's brightness filter (1.3 when unset).
- `card_class:` (string) - Classes for the card.
- `color_variant:` (symbol) - one of colorful|mono|ocean|sunset, default "colorful" - The palette: :colorful, :ocean, :sunset or :mono.
- `duration:` (float) - Seconds per turn (sm, md) or per run along the edge (line).
- `hue_range:` (float) - Degrees the hue sways either way (30 when unset; line caps it at 13).
- `saturation:` (float) - The beam's saturation filter (the size's own when unset).
- `size:` (symbol) - one of default|sm, default "default" - The card's density: :default, or :sm for tighter spacing.
- `static_colors:` (boolean) - default false - Stops the hue sway (mono never sways).
- `strength:` (float) - Scales the whole beam, from 0 to 1.
- `theme:` (symbol) - one of auto|dark|light, default "auto" - The beam's light or dark strength; :auto follows the page's dark class.
Slots: title (The heading, balanced over its lines.), description (The muted paragraph under the title.), action (The header's corner control.), footer (The bottom row. class: merges into it; other options ride onto it.; with_footer yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-border-beam-card` - The wrapper: the beam's state | states: data-beam-size=sm|md|line (always - beam_size:); data-color=colorful|mono|ocean|sunset (always - color_variant:); data-theme=auto|dark|light (always - theme:); data-static=true|false (always - static_colors:, or mono); data-active=true|false (always - active:)
- PART `cult-ui-border-beam-card-beam` - The frame over the card's border box: the inner glow (::before) and the stroke (::after)
- PART `cult-ui-border-beam-card-bloom` - The blurred bloom over the stroke
- RULE: Compose with the slots: with_title, with_description and with_action fill the header, the block is the body, with_footer(class:) holds the bottom row.
- RULE: size: is the card's density (:default or :sm); beam_size: is the beam (:sm, :md or :line).
- RULE: id:, class: and style: go to the wrapper; card_class: adds classes to the card.
