# community_lucide_animated_switch_camera - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_switch_camera (`lucide_animated_switch_camera`)

Class: Community::LucideAnimatedSwitchCamera::Component - BEM block `community-lucide_animated_switch_camera`.
- `size:` (integer) - default 24 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-switch-camera` - The inline root holding the svg
- PART `lucide-animated-switch-camera-frame-left` - The left half of the camera frame
- PART `lucide-animated-switch-camera-frame-right` - The right half of the camera frame
- PART `lucide-animated-switch-camera-arrow-bottom` - The lower arrow head
- PART `lucide-animated-switch-camera-arrow-top` - The upper arrow head
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
