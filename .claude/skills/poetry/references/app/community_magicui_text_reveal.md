# community_magicui_text_reveal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_text_reveal (`magicui_text_reveal`)

Class: Community::MagicuiTextReveal::Component - BEM block `community-magicui_text_reveal`.
- `text:` (string) - required - The sentence that reveals, plain text.
- PART `magicui-text-reveal` - The tall section the reader scrolls through | vars: --magicui-text-reveal-progress (how far the reader has scrolled through it, 0 to 1 (1 on the server)); --magicui-text-reveal-count (how many words the sentence has)
- PART `magicui-text-reveal-word` - One word: a faint copy under the copy that fills in | vars: --magicui-text-reveal-index (the word's place in the sentence, from 0)
- WIRING root: `community--magicui-text-reveal` registers
- BEHAVIOR scroll_value (activated by its JS) - Progress from 0 to 1 tied to scrolling; the finished state under reduced motion.
- RULE: text: is one sentence, plain; the section is twice the viewport tall so the reader has room to scroll it in.
- RULE: Pass class: to change the section's height (h-[300vh] reveals more slowly).
