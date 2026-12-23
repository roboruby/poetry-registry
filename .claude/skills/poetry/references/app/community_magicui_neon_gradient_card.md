# community_magicui_neon_gradient_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_neon_gradient_card (`magicui_neon_gradient_card`)

Class: Community::MagicuiNeonGradientCard::Component - BEM block `community-magicui_neon_gradient_card`.
- `border_radius:` (integer) - default 20 - Outer corner radius, in pixels.
- `border_size:` (integer) - default 2 - Width of the neon border, in pixels.
- `first_color:` (string) - default "var(--chart-1)" - Gradient's first colour, any CSS colour.
- `second_color:` (string) - default "var(--chart-4)" - Gradient's second colour, any CSS colour.
- PART `magicui-neon-gradient-card` - The root carrying the size, radius and colours
- PART `magicui-neon-gradient-card-content` - The card face; its ::before is the ring, its ::after the glow
- RULE: Wrap the card's content in the block; the card fills its parent's width, give it max-w-* and min-h-* through class:.
- RULE: first_color: and second_color: take any CSS colour; border_size: and border_radius: are pixels.
