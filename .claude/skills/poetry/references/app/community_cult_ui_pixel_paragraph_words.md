# community_cult_ui_pixel_paragraph_words - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_pixel_paragraph_words (`cult_ui_pixel_paragraph_words`)

Class: Community::CultUiPixelParagraphWords::Component - BEM block `community-cult_ui_pixel_paragraph_words`.
- `font:` (symbol) - one of square|grid|circle|triangle|line, default "square" - The pixel face: :square, :grid, :circle, :triangle or :line.
- `pixel_word_class:` (string) - Classes for each pixel word's span.
- `pixel_words:` (any) - default [] - The words or phrases shown in the pixel face.
- `tag:` (symbol) - one of p|span|div, default "p" - The element the paragraph renders as: :p, :span or :div.
- `text:` (string) - The paragraph's text; the block's text when not given.
- PART `cult-ui-pixel-paragraph-words` - The root, the p, span or div holding the runs; class: styles it, data-face names the pixel face
- PART `cult-ui-pixel-paragraph-words-word` - One matched run, in the pixel face
- WIRING root: `community--cult-ui-pixel-paragraph-words` registers; values text, pixel_words, font, tag, pixel_word_class; actions command on command
- RULE: The faces are the host's fonts, never bundled: define --font-pixel-square, --font-pixel-grid, --font-pixel-circle, --font-pixel-triangle and --font-pixel-line (Geist Pixel's five faces in the original); where one is missing the words show in the paragraph's own font.
- RULE: Size and colour the paragraph with class: on the root; style the pixel words with pixel_word_class:.
- RULE: With an id:, controls on the page tune it at once: data-cult-ui-pixel-paragraph-words-for: the id and data-cult-ui-pixel-paragraph-words-option: an option's name (text, pixel_words as comma-separated words, font, tag). A button with commandfor: the id and command: "--font" (value: a face) sets the face.
