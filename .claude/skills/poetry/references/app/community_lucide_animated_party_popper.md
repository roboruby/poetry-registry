# community_lucide_animated_party_popper - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_party_popper (`lucide_animated_party_popper`)

Class: Community::LucideAnimatedPartyPopper::Component - BEM block `community-lucide_animated_party_popper`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-party-popper` - The inline root holding the icon
- PART `lucide-animated-party-popper-cone-1` - The cone's outer edge: kicks back and settles
- PART `lucide-animated-party-popper-cone-2` - The cone's body: kicks back and settles
- PART `lucide-animated-party-popper-dot-1` - A confetti dot: bursts out
- PART `lucide-animated-party-popper-dot-2` - A confetti dot: bursts out
- PART `lucide-animated-party-popper-dot-3` - A confetti dot: bursts out
- PART `lucide-animated-party-popper-dot-4` - A confetti dot: bursts out
- PART `lucide-animated-party-popper-streamer-1` - A streamer: draws and bursts out
- PART `lucide-animated-party-popper-streamer-2` - A streamer: draws and bursts out
- PART `lucide-animated-party-popper-streamer-3` - A streamer: draws and bursts out
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
