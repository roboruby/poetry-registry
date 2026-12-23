# community_lucide_animated_git_compare_arrows - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_compare_arrows (`lucide_animated_git_compare_arrows`)

Class: Community::LucideAnimatedGitCompareArrows::Component - BEM block `community-lucide_animated_git_compare_arrows`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-compare-arrows` - The inline root holding the svg
- PART `lucide-animated-git-compare-arrows-source` - The left circle, which draws itself in first
- PART `lucide-animated-git-compare-arrows-shaft` - The two arrow shafts, which draw in from their far ends together
- PART `lucide-animated-git-compare-arrows-head` - The two arrowheads, which fade in with the shafts
- PART `lucide-animated-git-compare-arrows-target` - The right circle, which draws itself in last
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
