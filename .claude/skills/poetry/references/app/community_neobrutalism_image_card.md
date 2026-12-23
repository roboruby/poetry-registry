# community_neobrutalism_image_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_neobrutalism_image_card (`neobrutalism_image_card`)

Class: Community::NeobrutalismImageCard::Component - BEM block `community-neobrutalism_image_card`.
- `alt:` (string) - The picture's description. Defaults to the caption.
- `caption:` (string) - required - The text under the picture.
- `src:` (string) - required - The picture's address.
- PART `neobrutalism-image-card` - The figure
- PART `neobrutalism-image-card-image` - The picture
- PART `neobrutalism-image-card-caption` - The caption under a 2px rule
- RULE: src: and caption: are both required. alt: defaults to the caption, so pass it only when the picture needs a different description.
- RULE: The card is 250px wide; pass class: "w-80" or similar to change it.
