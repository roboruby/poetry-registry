# community_cult_ui_text_gif - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_text_gif (`cult_ui_text_gif`)

Class: Community::CultUiTextGif::Component - BEM block `community-cult_ui_text_gif`.
- `fallback_color:` (string) - default "var(--foreground)" - The words' colour until the image has loaded, and when it fails: any CSS colour.
- `font:` (symbol) - one of default|serif|mono, default "default" - The font: :default is the page's sans, :serif or :mono.
- `gif_url:` (string) - required - The address of the image shown through the words.
- `size:` (symbol) - one of default|xxs|xs|sm|md|lg|xl|xxl|xll|xxxl, default "default" - The type step, :xxs to :xxxl; :default matches :md.
- `text:` (string) - required - The words to draw.
- `transition_duration:` (integer) - default 300 - Milliseconds the colour change takes.
- `weight:` (symbol) - one of default|thin|base|normal|medium|semi|bold|black, default "default" - The weight: :thin, :semi, :bold or :black; :default is bold.
- PART `cult-ui-text-gif` - The inline box holding the words; class: and other attributes land here
- PART `cult-ui-text-gif-text` - The words, with the image clipped to them once it has loaded | states: data-loaded=true (once the image has loaded)
- WIRING root: `community--cult-ui-text-gif` registers; values gif_url, text, size, weight, font, fallback_color, transition_duration
- WIRING text: `community--cult-ui-text-gif` targets text
- RULE: text: is the words and gif_url: the image they are cut from; both are required. Pick size: for the look.
- RULE: fallback_color: takes any CSS colour, theme tokens such as var(--chart-1) included, and defaults to the foreground. With an id:, a control on the page changes the text at once: data-cult-ui-text-gif-for: the id and data-cult-ui-text-gif-option: text, gif_url, size, weight or font.
