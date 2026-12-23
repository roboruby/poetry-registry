# community_lucide_animated_workflow - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_workflow (`lucide_animated_workflow`)

Class: Community::LucideAnimatedWorkflow::Component - BEM block `community-lucide_animated_workflow`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-workflow` - The inline root holding the svg
- PART `lucide-animated-workflow-box-1` - The first box, which draws in and fades on hover
- PART `lucide-animated-workflow-connector` - The connector between the boxes, which draws in after them
- PART `lucide-animated-workflow-box-2` - The second box, which draws in and fades on hover
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
