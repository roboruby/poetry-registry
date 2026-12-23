# community_cult_ui_texture_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_texture_card (`cult_ui_texture_card`)

Class: Community::CultUiTextureCard::Component - BEM block `community-cult_ui_texture_card`.
- `styled:` (boolean) - default false - The 24px card with its own pale gradient behind the borders (dark grey in the dark scheme); false follows the theme's --radius and puts a card to secondary gradient inside the borders.
- PART `cult-ui-texture-card` - The outer border, and the gradient behind it when styled | states: data-styled= (styled: true)
- PART `cult-ui-texture-card-edge-1` - The second border, a pixel tighter in its corner
- PART `cult-ui-texture-card-edge-2` - The third border
- PART `cult-ui-texture-card-edge-3` - The fourth border
- PART `cult-ui-texture-card-inner` - The innermost border holding the block, in the card's grey text
- PART `cult-ui-texture-card-header` - card.header: a block 24px clear of the card's top or bottom edge
- PART `cult-ui-texture-card-title` - card.title: the heading (h3 unless tag: says otherwise)
- PART `cult-ui-texture-card-description` - card.description: a small line under the title
- PART `cult-ui-texture-card-body` - card.body: the padded content
- PART `cult-ui-texture-card-footer` - card.footer: a padded row with its items spread apart
- PART `cult-ui-texture-card-separator` - card.separator: a two pixel line, light over dark
- RULE: The block yields the card: write its parts in order with card.header, card.title, card.description, card.body, card.footer and card.separator; each renders where it is written.
- RULE: styled: true is the 24px card with its own gradient behind the borders; without it the corners follow the theme's --radius.
- RULE: Every part takes class: (merged after its own) and any other attribute; card.title takes tag: (h3 by default) to fit the page outline.
