# community_lucide_animated_folder_tree - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_folder_tree (`lucide_animated_folder_tree`)

Class: Community::LucideAnimatedFolderTree::Component - BEM block `community-lucide_animated_folder_tree`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-folder-tree` - The inline root holding the svg
- PART `lucide-animated-folder-tree-panel-top` - The top panel, which draws in at 0.1s
- PART `lucide-animated-folder-tree-panel-bottom` - The bottom panel, which draws in at 0.8s
- PART `lucide-animated-folder-tree-branch-top` - The upper branch, which draws in at 0.45s
- PART `lucide-animated-folder-tree-branch-bottom` - The lower branch, which draws in at 1.15s
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
