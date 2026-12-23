# community_lucide_animated_atom - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_atom (`lucide_animated_atom`)

Class: Community::LucideAnimatedAtom::Component - BEM block `community-lucide_animated_atom`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-atom` - The inline root holding the icon
- PART `lucide-animated-atom-nucleus` - The nucleus: draws in first
- PART `lucide-animated-atom-orbit-a` - The first orbit: draws in 0.3s later
- PART `lucide-animated-atom-orbit-b` - The second orbit: draws in 0.6s later
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
