# community_lucide_animated_git_compare - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_git_compare (`lucide_animated_git_compare`)

Class: Community::LucideAnimatedGitCompare::Component - BEM block `community-lucide_animated_git_compare`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-git-compare` - The inline root holding the svg
- PART `lucide-animated-git-compare-end` - The bottom right circle
- PART `lucide-animated-git-compare-right` - The path leading to the right side
- PART `lucide-animated-git-compare-left` - The path leading to the left side
- PART `lucide-animated-git-compare-start` - The top left circle
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
