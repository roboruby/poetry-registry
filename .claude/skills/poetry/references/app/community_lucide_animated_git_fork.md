# community_lucide_animated_git_fork - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_fork (`lucide_animated_git_fork`)

Class: Community::LucideAnimatedGitFork::Component - BEM block `community-lucide_animated_git_fork`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-fork` - The inline root holding the svg
- PART `lucide-animated-git-fork-root` - The bottom circle
- PART `lucide-animated-git-fork-bridge` - The U shaped bridge
- PART `lucide-animated-git-fork-left` - The top left circle
- PART `lucide-animated-git-fork-right` - The top right circle
- PART `lucide-animated-git-fork-stem` - The short stem
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
