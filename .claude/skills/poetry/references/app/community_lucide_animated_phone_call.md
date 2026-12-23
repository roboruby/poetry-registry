# community_lucide_animated_phone_call - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_phone_call (`lucide_animated_phone_call`)

Class: Community::LucideAnimatedPhoneCall::Component - BEM block `community-lucide_animated_phone_call`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-phone-call` - The inline root holding the icon
- PART `lucide-animated-phone-call-svg` - The svg: animates as a whole
- PART `lucide-animated-phone-call-arc-outer` - Arc outer: animated on its own
- PART `lucide-animated-phone-call-arc-inner` - Arc inner: animated on its own
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
