# community_lucide_animated_bookmark_minus - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_bookmark_minus (`lucide_animated_bookmark_minus`)

Class: Community::LucideAnimatedBookmarkMinus::Component - BEM block `community-lucide_animated_bookmark_minus`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-bookmark-minus` - The inline root holding the svg
- PART `lucide-animated-bookmark-minus-bookmark` - The bookmark outline, which squashes and stretches
- PART `lucide-animated-bookmark-minus-minus` - The minus line, which draws itself in
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
