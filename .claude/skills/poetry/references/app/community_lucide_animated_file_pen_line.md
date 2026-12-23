# community_lucide_animated_file_pen_line - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_file_pen_line (`lucide_animated_file_pen_line`)

Class: Community::LucideAnimatedFilePenLine::Component - BEM block `community-lucide_animated_file_pen_line`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-file-pen-line` - The inline root holding the svg
- PART `lucide-animated-file-pen-line-pen` - The pen, which wobbles twice and holds a slight tilt
- PART `lucide-animated-file-pen-line-line` - The text line, which stretches from 1 to 5 units
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
