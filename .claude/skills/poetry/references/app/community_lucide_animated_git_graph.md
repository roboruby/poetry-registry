# community_lucide_animated_git_graph - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_graph (`lucide_animated_git_graph`)

Class: Community::LucideAnimatedGitGraph::Component - BEM block `community-lucide_animated_git_graph`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-graph` - The inline root holding the svg
- PART `lucide-animated-git-graph-top-left` - The top left circle
- PART `lucide-animated-git-graph-left-link` - The link between the left circles
- PART `lucide-animated-git-graph-bottom-left` - The bottom left circle
- PART `lucide-animated-git-graph-trunk` - The vertical trunk
- PART `lucide-animated-git-graph-top-right` - The top right circle
- PART `lucide-animated-git-graph-arc` - The curve into the right circle
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
