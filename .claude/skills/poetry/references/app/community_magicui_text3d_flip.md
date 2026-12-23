# community_magicui_text3d_flip - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_text3d_flip (`magicui_text_3d_flip`)

Class: Community::MagicuiText3dFlip::Component - BEM block `community-magicui_text3d_flip`.
- `as:` (symbol) - one of div|h1|h2|h3|h4|h5|h6|li|p|span, default "p" - The element: div, h1 to h6, li, p or span.
- `damping:` (float) - default 30 - The spring's damping.
- `flip_text_class:` (string) - Classes for the face each turn brings round.
- `rotate_direction:` (symbol) - one of top|right|bottom|left, default "right" - Where each letter turns: top, right, bottom or left.
- `stagger:` (integer) - default 50 - Milliseconds between one letter's start and the next.
- `stagger_from:` (string) - default "first" - Where the stagger starts: first, last, center, random, or a letter's index.
- `stiffness:` (float) - default 300 - The spring's stiffness.
- `text:` (string) - required - The text to show and flip.
- `text_class:` (string) - Classes for the letters at rest.
- PART `magicui-text3d-flip` - The text element; data-direction names the turn
- PART `magicui-text3d-flip-word` - One word, kept on one line
- PART `magicui-text3d-flip-char` - One letter's box, the element that turns
- PART `magicui-text3d-flip-face` - The letter at rest
- PART `magicui-text3d-flip-back` - The letter on the face the turn brings round
- WIRING root: `community--magicui-text-3d-flip` registers; values direction, stagger, from, stiffness, damping; actions flip on mouseenter
- WIRING char: `community--magicui-text-3d-flip` targets char
- RULE: text: is the real text, rendered by the server and read whole by screen readers; the flip is decoration.
- RULE: text_class: styles the letters at rest and flip_text_class: the face the turn brings round; give them different colours or backgrounds to show the turn.
