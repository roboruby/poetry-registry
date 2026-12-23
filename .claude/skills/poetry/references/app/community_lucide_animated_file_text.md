# community_lucide_animated_file_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_file_text (`lucide_animated_file_text`)

Class: Community::LucideAnimatedFileText::Component - BEM block `community-lucide_animated_file_text`.
- `size:` (integer) - default 28 - Width and height in pixels.
- `stroke_width:` (float) - default 2 - The stroke width in the 24-unit viewBox.
- `trigger:` (symbol) - one of self|host, default "self" - What starts the animation: :self its own hover, :host the nearest data-lucide-animated-host element's hover or focus.
- PART `lucide-animated-file-text` - The inline root holding the icon
- PART `lucide-animated-file-text-svg` - The inner svg: scales up slightly
- PART `lucide-animated-file-text-line-1` - The top text line: retracts and regrows
- PART `lucide-animated-file-text-line-2` - The middle text line: retracts and regrows
- PART `lucide-animated-file-text-line-3` - The bottom text line: retracts and regrows
- RULE: A decorative icon: it is aria-hidden, so the link or button around it carries the words.
- RULE: trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host element is hovered or focused; data-animate="true" set by a script starts it.
