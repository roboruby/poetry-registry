# community_lucide_animated_folder_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_folder_input (`lucide_animated_folder_input`)

Class: Community::LucideAnimatedFolderInput::Component - BEM block `community-lucide_animated_folder_input`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-folder-input` - The inline root holding the svg
- PART `lucide-animated-folder-input-arrow` - The arrow group (the line and the chevron), which nudges right and back
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
