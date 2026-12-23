# community_lucide_animated_folder_plus - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_folder_plus (`lucide_animated_folder_plus`)

Class: Community::LucideAnimatedFolderPlus::Component - BEM block `community-lucide_animated_folder_plus`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-folder-plus` - The inline root holding the svg
- PART `lucide-animated-folder-plus-vertical` - The plus's vertical bar, which draws in 0.1s after the horizontal one
- PART `lucide-animated-folder-plus-horizontal` - The plus's horizontal bar, which draws in first
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
