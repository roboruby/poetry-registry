# community_lucide_animated_gallery_horizontal_end - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_gallery_horizontal_end (`lucide_animated_gallery_horizontal_end`)

Class: Community::LucideAnimatedGalleryHorizontalEnd::Component - BEM block `community-lucide_animated_gallery_horizontal_end`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-gallery-horizontal-end` - The inline root holding the svg
- PART `lucide-animated-gallery-horizontal-end-near` - The inner slide edge (M6 5v14), which slides in 4px and fades up
- PART `lucide-animated-gallery-horizontal-end-far` - The outer slide edge (M2 7v10), which slides in 2px and fades up a quarter second later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
