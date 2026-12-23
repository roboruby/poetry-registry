# community_magicui_hyper_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_hyper_text (`magicui_hyper_text`)

Class: Community::MagicuiHyperText::Component - BEM block `community-magicui_hyper_text`.
- `animate_on_hover:` (boolean) - default true - Scrambles again when the pointer enters.
- `as:` (symbol) - one of article|div|h1|h2|h3|h4|h5|h6|li|p|section|span, default "div" - The element: article, div, h1 to h6, li, p, section or span.
- `character_set:` (string) - default "ABCDEFGHIJKLMNOPQRSTUVWXYZ" - The letters the scramble draws from.
- `delay:` (integer) - default 0 - Milliseconds to wait before the first scramble.
- `duration:` (integer) - default 800 - How long the scramble runs, in milliseconds.
- `start_on_view:` (boolean) - default false - Waits to scramble until the text scrolls into view.
- `text:` (string) - required - The text to show and scramble.
- PART `magicui-hyper-text` - The text element
- PART `magicui-hyper-text-letter` - One letter, in a monospace face
- WIRING root: `community--magicui-hyper-text` registers; values duration, delay, start_on_view, animate_on_hover, characters; actions hover on mouseenter
- WIRING letter: `community--magicui-hyper-text` targets letter
- RULE: text: is the real text, shown at once by the server; the scramble is decoration on top.
- RULE: character_set: is a string of the letters the scramble draws from, uppercase A to Z when blank.
