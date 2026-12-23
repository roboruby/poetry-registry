# community_lucide_animated_circle_dollar_sign - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_circle_dollar_sign (`lucide_animated_circle_dollar_sign`)

Class: Community::LucideAnimatedCircleDollarSign::Component - BEM block `community-lucide_animated_circle_dollar_sign`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-circle-dollar-sign` - The inline root holding the svg
- PART `lucide-animated-circle-dollar-sign-s` - The S stroke, which is drawn on
- PART `lucide-animated-circle-dollar-sign-bar` - The vertical bar, which is drawn on after the S
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
