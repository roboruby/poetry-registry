# community_lucide_animated_audio_lines - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_audio_lines (`lucide_animated_audio_lines`)

Class: Community::LucideAnimatedAudioLines::Component - BEM block `community-lucide_animated_audio_lines`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-audio-lines` - The inline root holding the icon
- PART `lucide-animated-audio-lines-bar-1` - First bar: morphs short and back over 1.5s
- PART `lucide-animated-audio-lines-bar-2` - Second bar: morphs short and back over 1s
- PART `lucide-animated-audio-lines-bar-3` - Third bar: morphs tall and back over 0.8s
- PART `lucide-animated-audio-lines-bar-4` - Fourth bar: morphs short and back over 1.5s
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
