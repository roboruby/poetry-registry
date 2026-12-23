# community_cult_ui_organic_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_organic_card (`cult_ui_organic_card`)

Class: Community::CultUiOrganicCard::Component - BEM block `community-cult_ui_organic_card`.
- `alt:` (string) - default "" - The image's description; blank when it is decoration.
- `background_color:` (string) - default "var(--card)" - The surface and the band's colour, any CSS colour; the card token by default.
- `entrance:` (boolean) - default true - The parts fade in and rise 150 to 400ms apart when the card appears; false shows them at rest.
- `href:` (string) - Makes the whole card a link to this address; without it the card is a plain block.
- `image_class:` (string) - Classes merged onto the image, for its height (h-[138px] sm:h-[168px] by default).
- `src:` (string) - The image at the top of the body; none without it.
- `title_tag:` (symbol) - one of h1|h2|h3|h4|h5|h6, default "h3" - The title's heading element.
Slots: eyebrow (The small uppercase line over the title (Product update).), title (The heading (title_tag:, h3 by default).), description (The muted paragraph under the title.), footer_label (The words on the band at the bottom-left; Read more by default.), footer_icon (The glyph in the round badge in the notch; an arrow pointing right by default.).
- PART `cult-ui-organic-card` - The card: a link with href:, a block without; it clips the body and the band to its corners | states: data-entrance=true|false (always - entrance:) | vars: --cult-ui-organic-card-surface (the surface and the band's colour (background_color:))
- PART `cult-ui-organic-card-body` - The surface holding the image and the words
- PART `cult-ui-organic-card-text` - The column of the image, the eyebrow, the title, the description and the block
- PART `cult-ui-organic-card-image` - The image across the top
- PART `cult-ui-organic-card-eyebrow` - The small uppercase line
- PART `cult-ui-organic-card-title` - The heading
- PART `cult-ui-organic-card-description` - The muted paragraph
- PART `cult-ui-organic-card-band` - The band under the body, its edge dropping into the notch at the bottom-right
- PART `cult-ui-organic-card-band-path` - The band's shape; its slope slides left while the card is hovered
- PART `cult-ui-organic-card-footer` - The row over the band: the label at the left, the icon in the notch
- PART `cult-ui-organic-card-footer-label` - The words on the band
- PART `cult-ui-organic-card-footer-icon` - The round badge in the notch; it grows while the card is hovered
- RULE: href: makes the whole card a link; without it the card is a plain block. Never put another link or button in the card.
- RULE: background_color: is any CSS colour for the surface and the band (the card token by default); keep text tokens readable on it.
- RULE: src: is the image at the top (alt: describes it); image_class: sets its height (h-[138px] sm:h-[168px] by default).
- RULE: with_eyebrow, with_title, with_description and the block fill the body in that order; with_footer_label (Read more by default) and with_footer_icon (an arrow by default) sit on the band.
