# community_cult_ui_pixel_paragraph_words_inverse - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_pixel_paragraph_words_inverse (`cult_ui_pixel_paragraph_words_inverse`)

Class: Community::CultUiPixelParagraphWordsInverse::Component - BEM block `community-cult_ui_pixel_paragraph_words_inverse`.
- `pixel_font:` (symbol) - one of square|grid|circle|triangle|line, default "square" - The pixel face of the base text: :square, :grid, :circle, :triangle or :line.
- `plain_font:` (symbol) - one of sans|mono, default "sans" - The font of the plain words: :sans or :mono.
- `plain_word_class:` (string) - Classes for each plain word's span.
- `plain_words:` (any) - default [] - The words or phrases shown in the plain font.
- `tag:` (symbol) - one of p|span|div, default "p" - The element the paragraph renders as: :p, :span or :div.
- `text:` (string) - The paragraph's text; the block's text when not given.
- PART `cult-ui-pixel-paragraph-words-inverse` - The root, the p, span or div holding the runs; class: styles it, data-face names the pixel face
- PART `cult-ui-pixel-paragraph-words-inverse-word` - One matched run, in the plain font
- WIRING root: `community--cult-ui-pixel-paragraph-words-inverse` registers; values text, plain_words, pixel_font, plain_font, tag, plain_word_class; actions command on command
- RULE: The faces are the host's fonts, never bundled: define --font-pixel-square, --font-pixel-grid, --font-pixel-circle, --font-pixel-triangle and --font-pixel-line (Geist Pixel's five faces in the original); where one is missing the paragraph shows in its inherited font.
- RULE: Size and colour the paragraph with class: on the root; style the plain words with plain_word_class:.
- RULE: With an id:, controls on the page tune it at once: data-cult-ui-pixel-paragraph-words-inverse-for: the id and data-cult-ui-pixel-paragraph-words-inverse-option: an option's name (text, plain_words as comma-separated words, pixel_font, plain_font, tag). A button with commandfor: the id and command: "--pixel-font" or "--plain-font" (value: a face or sans/mono) sets it.
