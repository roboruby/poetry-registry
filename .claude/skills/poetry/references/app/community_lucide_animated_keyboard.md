# community_lucide_animated_keyboard - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_keyboard (`lucide_animated_keyboard`)

Class: Community::LucideAnimatedKeyboard::Component - BEM block `community-lucide_animated_keyboard`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-keyboard` - The inline root holding the icon
- PART `lucide-animated-keyboard-key1` - Key 1: dims and returns
- PART `lucide-animated-keyboard-key2` - Key 2: dims and returns
- PART `lucide-animated-keyboard-key3` - Key 3: dims and returns
- PART `lucide-animated-keyboard-key4` - Key 4: dims and returns
- PART `lucide-animated-keyboard-key5` - Key 5: dims and returns
- PART `lucide-animated-keyboard-key6` - Key 6: dims and returns
- PART `lucide-animated-keyboard-key7` - Key 7: dims and returns
- PART `lucide-animated-keyboard-key8` - Key 8: dims and returns
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
