# community_magicui_border_beam - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_border_beam (`magicui_border_beam`)

Class: Community::MagicuiBorderBeam::Component - BEM block `community-magicui_border_beam`.
- `border_width:` (float) - default 1 - Ring width in px.
- `color_from:` (string) - default "var(--chart-1)" - Gradient head color, any CSS color.
- `color_to:` (string) - default "var(--chart-4)" - Gradient middle color, any CSS color.
- `delay:` (float) - default 0 - Seconds the animation starts ahead by.
- `duration:` (float) - default 6 - Seconds per lap.
- `initial_offset:` (float) - default 0 - Start position, 0 to 100.
- `reverse:` (boolean) - default false - Travel the opposite way.
- `size:` (integer) - default 50 - Beam size in px.
- PART `magicui-border-beam` - The masked ring overlay
- PART `magicui-border-beam-dot` - The traveling gradient
- RULE: Place inside a relatively positioned container with rounded corners; the beam follows the container's radius.
- RULE: size: is the beam's length in px, duration: and delay: are seconds, border_width: is px; initial_offset: is 0 to 100.
