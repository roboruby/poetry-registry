# community_lucide_animated_git_commit_vertical - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_commit_vertical (`lucide_animated_git_commit_vertical`)

Class: Community::LucideAnimatedGitCommitVertical::Component - BEM block `community-lucide_animated_git_commit_vertical`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-commit-vertical` - The inline root holding the svg
- PART `lucide-animated-git-commit-vertical-top` - The top line, which draws in first
- PART `lucide-animated-git-commit-vertical-dot` - The commit dot, which draws in after the top line
- PART `lucide-animated-git-commit-vertical-bottom` - The bottom line, which draws in last
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
