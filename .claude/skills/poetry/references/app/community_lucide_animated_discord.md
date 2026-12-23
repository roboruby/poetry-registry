# community_lucide_animated_discord - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_discord (`lucide_animated_discord`)

Class: Community::LucideAnimatedDiscord::Component - BEM block `community-lucide_animated_discord`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 3.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-discord` - The inline root holding the svg
- PART `lucide-animated-discord-shell-left` - The left half of the face outline
- PART `lucide-animated-discord-eye-left` - The left eye
- PART `lucide-animated-discord-shell-right` - The right half of the face outline
- PART `lucide-animated-discord-smile` - The mouth line
- PART `lucide-animated-discord-eye-right` - The right eye
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
