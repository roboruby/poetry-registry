# community_magicui_morphing_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_morphing_text (`magicui_morphing_text`)

Class: Community::MagicuiMorphingText::Component - BEM block `community-magicui_morphing_text`.
- `cooldown_time:` (float) - default 0.5 - Seconds each phrase rests before the next morph.
- `morph_time:` (float) - default 1.5 - Seconds each morph takes.
- `texts:` (any) - default [] - The phrases to morph through, in order.
- PART `magicui-morphing-text` - The root with the threshold filter
- PART `magicui-morphing-text-first` - The phrase on show
- PART `magicui-morphing-text-second` - The phrase morphing in
- PART `magicui-morphing-text-filters` - The zero-size SVG holding the threshold filter
- WIRING root: `community--magicui-morphing-text` registers; values phrases, morph_time, cooldown_time
- WIRING first: `community--magicui-morphing-text` targets first
- WIRING second: `community--magicui-morphing-text` targets second
- RULE: texts: is an array of short phrases; the first is shown by the server and the rest are morphed through in a loop.
- RULE: Sized by the original's classes (40pt, 6rem on large screens); pass class: to change size or width.
