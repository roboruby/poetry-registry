# community_magicui_text_animate - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_text_animate (`magicui_text_animate`)

Class: Community::MagicuiTextAnimate::Component - BEM block `community-magicui_text_animate`.
- `accessible:` (boolean) - default true - Gives assistive technology the whole text once and hides the pieces.
- `animation:` (symbol) - one of fade_in|blur_in|blur_in_up|blur_in_down|slide_up|slide_down|slide_left|slide_right|scale_up|scale_down, default "fade_in" - The preset: fade_in, blur_in, blur_in_up, blur_in_down, slide_up, slide_down, slide_left, slide_right, scale_up or scale_down.
- `by:` (symbol) - one of text|word|character|line, default "word" - How to split it: text, word, character or line.
- `delay:` (float) - default 0.0 - Seconds before the first piece starts.
- `duration:` (float) - default 0.3 - Seconds over which the pieces start, one after another.
- `once:` (boolean) - default false - With start_on_view, plays only the first time it comes into view.
- `segment_class:` (string) - Classes added to every piece.
- `start_on_view:` (boolean) - default true - Waits until the text scrolls into view.
- `tag:` (symbol) - one of article|div|h1|h2|h3|h4|h5|h6|li|p|section|span, default "p" - The element: article, div, h1 to h6, li, p, section or span.
- `text:` (string) - required - The text to animate, a plain string.
- PART `magicui-text-animate` - The text element; class: and other attributes land here | states: data-hidden (start_on_view only, while the text is out of view and waiting to play) | vars: --magicui-text-animate-x (the pieces' starting horizontal offset); --magicui-text-animate-y (the pieces' starting vertical offset); --magicui-text-animate-scale (the pieces' starting scale); --magicui-text-animate-blur (the pieces' starting blur); --magicui-text-animate-fade (how long a piece's fade takes); --magicui-text-animate-move (how long a piece's travel, blur and scale take); --magicui-text-animate-ease (the travel's easing (the spring for the scale presets))
- PART `magicui-text-animate-segment` - One piece: a word, a space, a character or a line | vars: --magicui-text-animate-at (when this piece starts)
- WIRING root: `community--magicui-text-animate` (if start_on_view) registers; values once
- RULE: An entrance for text that is already on the page: the finished text renders on the server and reads the same without motion.
- RULE: Split headlines by word or character; split by line only for text: with newlines in it, one line per piece.
