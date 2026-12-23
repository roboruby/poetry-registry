# community_lucide_animated_git_pull_request_closed - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_pull_request_closed (`lucide_animated_git_pull_request_closed`)

Class: Community::LucideAnimatedGitPullRequestClosed::Component - BEM block `community-lucide_animated_git_pull_request_closed`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-pull-request-closed` - The inline root holding the svg
- PART `lucide-animated-git-pull-request-closed-source` - The upper left circle, which draws itself in first
- PART `lucide-animated-git-pull-request-closed-line` - The vertical line under the source circle, which draws in from its far end
- PART `lucide-animated-git-pull-request-closed-cross` - The two strokes of the close cross, which fade in together
- PART `lucide-animated-git-pull-request-closed-stem` - The short stem above the target circle, which draws in from its far end
- PART `lucide-animated-git-pull-request-closed-target` - The lower right circle, which draws itself in last
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
