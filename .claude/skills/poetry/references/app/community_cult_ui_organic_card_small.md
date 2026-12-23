# community_cult_ui_organic_card_small - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_organic_card_small (`cult_ui_organic_card_small`)

Class: Community::CultUiOrganicCardSmall::Component - BEM block `community-cult_ui_organic_card_small`.
- `category:` (string) - The small uppercase label before the date.
- `date:` (string) - The date shown after the category, as written.
- `href:` (string) - default "#" - Where the card links to.
- `image:` (string) - The image address at the top of the card.
- `image_alt:` (string) - default "Card image" - The image's description.
- `surface_color:` (string) - default "#f0eee9" - The body's and the band's colour, any CSS colour.
- `title:` (string) - The heading, which also names the link.
- PART `cult-ui-organic-card-small` - The card: one link; it carries the surface colour as a custom property | vars: --cult-ui-organic-card-small-surface (the body's and the band's colour (surface_color:))
- PART `cult-ui-organic-card-small-shell` - The body and the band together
- PART `cult-ui-organic-card-small-body` - The surface holding the image and the words
- PART `cult-ui-organic-card-small-frame` - The box clipping the image
- PART `cult-ui-organic-card-small-image` - The image; it grows a little while the card is active
- PART `cult-ui-organic-card-small-meta` - The category and the date
- PART `cult-ui-organic-card-small-title` - The heading
- PART `cult-ui-organic-card-small-band` - The band under the body, its edge dropping into the notch
- PART `cult-ui-organic-card-small-band-path` - The band's shape; the notch fills while the card is active
- PART `cult-ui-organic-card-small-label` - The words on the band
- PART `cult-ui-organic-card-small-arrow` - The arrow in the notch; it steps right while the card is active
- RULE: The whole card is one link to href:; put no other link or button in it.
- RULE: surface_color: is any CSS colour for the body and the band; the text colours are fixed dark stone, so pick a light surface.
- RULE: image: is the image address, image_alt: describes it; category:, date: and title: are plain text.
