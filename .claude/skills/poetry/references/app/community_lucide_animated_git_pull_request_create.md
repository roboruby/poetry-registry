# community_lucide_animated_git_pull_request_create - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_pull_request_create (`lucide_animated_git_pull_request_create`)

Class: Community::LucideAnimatedGitPullRequestCreate::Component - BEM block `community-lucide_animated_git_pull_request_create`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-pull-request-create` - The inline root holding the svg
- PART `lucide-animated-git-pull-request-create-source` - The upper left circle, which draws itself in first
- PART `lucide-animated-git-pull-request-create-line` - The vertical line under the circle, which draws in from its far end
- PART `lucide-animated-git-pull-request-create-branch` - The branch curve and the stem under it, which draw in together
- PART `lucide-animated-git-pull-request-create-plus` - The horizontal stroke of the plus mark, which fades in last
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
