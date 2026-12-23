# community_lucide_animated_gallery_vertical_end - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_gallery_vertical_end (`lucide_animated_gallery_vertical_end`)

Class: Community::LucideAnimatedGalleryVerticalEnd::Component - BEM block `community-lucide_animated_gallery_vertical_end`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-gallery-vertical-end` - The inline root holding the svg
- PART `lucide-animated-gallery-vertical-end-near` - The wide upper edge (M5 6h14), which drops in 4px and fades up
- PART `lucide-animated-gallery-vertical-end-far` - The top edge (M7 2h10), which drops in 2px and fades up a quarter second later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
