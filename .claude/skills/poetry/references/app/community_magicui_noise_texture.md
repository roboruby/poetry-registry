# community_magicui_noise_texture - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_noise_texture (`magicui_noise_texture`)

Class: Community::MagicuiNoiseTexture::Component - BEM block `community-magicui_noise_texture`.
- `frequency:` (float) - default 0.4 - baseFrequency of the turbulence; higher is finer grain.
- `noise_opacity:` (float) - default 0.6 - Opacity of the noise rect.
- `octaves:` (integer) - default 6 - Octaves of the turbulence; more adds small-scale detail.
- `slope:` (float) - default 0.15 - Linear slope per channel after desaturation; sets contrast.
- PART `magicui-noise-texture` - The overlay svg
- RULE: Place inside a relatively positioned parent; the texture covers it. Give content above it a higher z-index.
