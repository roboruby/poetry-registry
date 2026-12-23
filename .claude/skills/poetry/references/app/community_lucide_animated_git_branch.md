# community_lucide_animated_git_branch - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_branch (`lucide_animated_git_branch`)

Class: Community::LucideAnimatedGitBranch::Component - BEM block `community-lucide_animated_git_branch`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-branch` - The inline root holding the svg
- PART `lucide-animated-git-branch-tip` - The top right commit circle
- PART `lucide-animated-git-branch-stem` - The vertical line
- PART `lucide-animated-git-branch-base` - The bottom left commit circle
- PART `lucide-animated-git-branch-arc` - The curve joining stem and tip
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
