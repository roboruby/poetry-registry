# community_lucide_animated_git_pull_request - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_pull_request (`lucide_animated_git_pull_request`)

Class: Community::LucideAnimatedGitPullRequest::Component - BEM block `community-lucide_animated_git_pull_request`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-pull-request` - The inline root holding the svg
- PART `lucide-animated-git-pull-request-target` - The lower right circle, which draws itself in first
- PART `lucide-animated-git-pull-request-source` - The upper left circle, which draws itself in third
- PART `lucide-animated-git-pull-request-curve` - The branch curve, which draws in from its far end
- PART `lucide-animated-git-pull-request-stem` - The vertical stem, which draws downward last
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
