# community_lucide_animated_git_commit_horizontal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_commit_horizontal (`lucide_animated_git_commit_horizontal`)

Class: Community::LucideAnimatedGitCommitHorizontal::Component - BEM block `community-lucide_animated_git_commit_horizontal`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-commit-horizontal` - The inline root holding the svg
- PART `lucide-animated-git-commit-horizontal-dot` - The commit dot, which draws in after the left line
- PART `lucide-animated-git-commit-horizontal-left` - The left line, which draws in first
- PART `lucide-animated-git-commit-horizontal-right` - The right line, which draws in last
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
