# community_cult_ui_bg_image_texture - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_bg_image_texture (`cult_ui_bg_image_texture`)

Class: Community::CultUiBgImageTexture::Component - BEM block `community-cult_ui_bg_image_texture`.
- `opacity:` (float) - default 0.5 - The texture's opacity, from 0 to 1.
- `src:` (string) - required - The texture image URL or asset path; it tiles across the box.
- PART `cult-ui-bg-image-texture` - The positioned root that holds the texture and the content
- PART `cult-ui-bg-image-texture-layer` - The decorative texture layer, tiled across the root
- PART `cult-ui-bg-image-texture-content` - The content above the texture
- RULE: The texture is decoration: it is hidden from assistive technology and never carries meaning.
- RULE: src: is a small seamless tile; it repeats in both directions. Keep opacity low enough for the content to stay legible.
