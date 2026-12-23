# community_lucide_animated_bot_message_square - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_bot_message_square (`lucide_animated_bot_message_square`)

Class: Community::LucideAnimatedBotMessageSquare::Component - BEM block `community-lucide_animated_bot_message_square`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-bot-message-square` - The inline root holding the icon
- PART `lucide-animated-bot-message-square-icon` - The svg: tilts, bobs and pulses once
- PART `lucide-animated-bot-message-square-bubble` - The speech bubble: pulses twice
- PART `lucide-animated-bot-message-square-eye-left` - The left eye: blinks
- PART `lucide-animated-bot-message-square-eye-right` - The right eye: blinks 0.1s later
- PART `lucide-animated-bot-message-square-dot-1` - Typing dot 1: pulses forever
- PART `lucide-animated-bot-message-square-dot-2` - Typing dot 2: pulses forever
- PART `lucide-animated-bot-message-square-dot-3` - Typing dot 3: pulses forever
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
