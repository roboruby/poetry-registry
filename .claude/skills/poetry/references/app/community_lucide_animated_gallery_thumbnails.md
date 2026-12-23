# community_lucide_animated_gallery_thumbnails - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_gallery_thumbnails (`lucide_animated_gallery_thumbnails`)

Class: Community::LucideAnimatedGalleryThumbnails::Component - BEM block `community-lucide_animated_gallery_thumbnails`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-gallery-thumbnails` - The inline root holding the svg
- PART `lucide-animated-gallery-thumbnails-dot-1` - Thumbnail dot 1, which fades in 0.15s after the hover starts
- PART `lucide-animated-gallery-thumbnails-dot-2` - Thumbnail dot 2, which fades in 0.3s after the hover starts
- PART `lucide-animated-gallery-thumbnails-dot-3` - Thumbnail dot 3, which fades in 0.45s after the hover starts
- PART `lucide-animated-gallery-thumbnails-dot-4` - Thumbnail dot 4, which fades in 0.6s after the hover starts
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
