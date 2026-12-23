# community_magicui_magic_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_magic_card (`magicui_magic_card`)

Class: Community::MagicuiMagicCard::Component - BEM block `community-magicui_magic_card`.
- `glow_angle:` (integer) - default 90 - The orb gradient's angle in degrees.
- `glow_blur:` (integer) - default 60 - The orb's blur in pixels.
- `glow_from:` (string) - default "var(--chart-1)" - The orb's first colour, any CSS colour.
- `glow_opacity:` (float) - default 0.9 - The orb's opacity while the pointer is over the card, 0 to 1.
- `glow_size:` (integer) - default 420 - The orb's diameter in pixels.
- `glow_to:` (string) - default "var(--chart-4)" - The orb's second colour, any CSS colour.
- `gradient_color:` (string) - default "var(--muted)" - The glow's colour in gradient mode, any CSS colour.
- `gradient_from:` (string) - default "var(--chart-1)" - The border gradient's inner colour, any CSS colour.
- `gradient_opacity:` (float) - default 0.8 - The glow's opacity in gradient mode, 0 to 1.
- `gradient_size:` (integer) - default 200 - The border gradient's and the glow's diameter in pixels.
- `gradient_to:` (string) - default "var(--chart-4)" - The border gradient's outer colour, any CSS colour.
- `mode:` (symbol) - one of gradient|orb, default "gradient" - gradient: a glow under the pointer; orb: a blurred orb that springs after it.
- PART `magicui-magic-card` - The root; its background draws the border gradient
- PART `magicui-magic-card-surface` - The surface inside the border
- PART `magicui-magic-card-glow` - The glow under the pointer (gradient mode)
- PART `magicui-magic-card-orb` - The blurred orb that follows the pointer (orb mode)
- PART `magicui-magic-card-content` - The card's content, above the effect
- WIRING root: `community--magicui-magic-card` registers; values mode, glow_opacity, size
- WIRING orb: `community--magicui-magic-card` targets orb
- RULE: Colours take any CSS colour; the defaults follow the theme. Opacities are 0 to 1, sizes and blur pixels, glow_angle degrees.
- RULE: The effect is decoration: the card reads the same without it, so never put state or information in it.
