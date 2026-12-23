# community_lucide_animated_bookmark_x - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_bookmark_x (`lucide_animated_bookmark_x`)

Class: Community::LucideAnimatedBookmarkX::Component - BEM block `community-lucide_animated_bookmark_x`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-bookmark-x` - The inline root holding the svg
- PART `lucide-animated-bookmark-x-bookmark` - The bookmark outline, which squashes and stretches
- PART `lucide-animated-bookmark-x-cross-first` - The cross's first stroke (custom 0), which draws in first
- PART `lucide-animated-bookmark-x-cross-second` - The cross's second stroke (custom 1), which draws in 0.1s later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
