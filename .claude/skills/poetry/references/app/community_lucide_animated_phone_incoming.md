# community_lucide_animated_phone_incoming - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_phone_incoming (`lucide_animated_phone_incoming`)

Class: Community::LucideAnimatedPhoneIncoming::Component - BEM block `community-lucide_animated_phone_incoming`.
- `size:` (integer) - default 24 - Width and height in pixels. The original ignores its size prop and draws 24; the default here is 24.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-phone-incoming` - The inline root holding the icon
- PART `lucide-animated-phone-incoming-arrow` - The arrow: swells and slides toward the handset
- PART `lucide-animated-phone-incoming-phone` - The handset: swells
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
