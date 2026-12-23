# community_magicui_highlighter - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_highlighter (`magicui_highlighter`)

Class: Community::MagicuiHighlighter::Component - BEM block `community-magicui_highlighter`.
- `action:` (symbol) - one of highlight|underline|box|circle|strike_through|crossed_off|bracket, default "highlight" - The mark: highlight, underline, box, circle, strike_through, crossed_off or bracket.
- `animation_duration:` (integer) - default 600 - How long the mark takes to draw, in milliseconds.
- `color:` (string) - default "var(--chart-1)" - The mark's colour, any CSS colour.
- `in_view:` (boolean) - default false - Waits to draw until the text scrolls into view, once.
- `iterations:` (integer) - default 2 - How many times the pen goes over the mark, 1 to 4 (a bracket is drawn once, as in the original).
- `padding:` (float) - default 2.0 - Room between the text and the mark, in pixels.
- `stroke_width:` (float) - default 1.5 - The pen's width in pixels (a highlight fills the text's height).
- PART `magicui-highlighter` - The inline-block wrapper around the text | states: data-action (always - the mark drawn); data-hidden (in_view only, while the controller holds a mark that has not come into view) | vars: --magicui-highlighter-color (the mark's colour)
- PART `magicui-highlighter-mark` - The SVG stretched over the text and twice the padding round it (behind the text for a highlight)
- PART `magicui-highlighter-stroke` - One stroke of the pen | vars: --magicui-highlighter-duration (how long this stroke draws); --magicui-highlighter-delay (when this stroke starts)
- WIRING root: `community--magicui-highlighter` (if in_view) registers
- RULE: Wrap a few words, inline in a sentence: the mark is one box over them, so keep it to a short phrase.
- RULE: color: takes any CSS colour; the default is the theme's chart-1. A highlight sits behind the text, so pick a colour the text reads on.
