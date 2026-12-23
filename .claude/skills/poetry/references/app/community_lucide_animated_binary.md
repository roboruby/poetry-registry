# community_lucide_animated_binary - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_binary (`lucide_animated_binary`)

Class: Community::LucideAnimatedBinary::Component - BEM block `community-lucide_animated_binary`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-binary` - The inline root holding the svg
- PART `lucide-animated-binary-out-0` - digit 0's zero outline, which flips out
- PART `lucide-animated-binary-in-0` - digit 0's one, which flips in
- PART `lucide-animated-binary-out-1` - digit 1's one, which flips out
- PART `lucide-animated-binary-in-1` - digit 1's zero outline, which flips in
- PART `lucide-animated-binary-out-2` - digit 2's one, which flips out
- PART `lucide-animated-binary-in-2` - digit 2's zero outline, which flips in
- PART `lucide-animated-binary-out-3` - digit 3's zero outline, which flips out
- PART `lucide-animated-binary-in-3` - digit 3's one, which flips in
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
