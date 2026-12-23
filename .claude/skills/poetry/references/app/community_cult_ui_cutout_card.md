# community_cult_ui_cutout_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_cutout_card (`cult_ui_cutout_card`)

Class: Community::CultUiCutoutCard::Component - BEM block `community-cult_ui_cutout_card`.
- `alt:` (string) - default "" - The image's description; blank when it is decoration.
- `media_class:` (string) - Classes merged onto the media, for its height (h-72 by default).
- `overlay:` (boolean) - default true - A wash of the page's background up from the media's bottom edge.
- `reveal_on_hover:` (boolean) - default true - Shows the action only while the card is hovered or has focus inside; false shows it always.
- `src:` (string) - The image across the top of the card; the media is the muted colour without one.
- `title_tag:` (symbol) - one of h1|h2|h3|h4|h5|h6, default "h3" - The title's heading element.
Slots: inset_label (The strip at the media's bottom-left corner: a short word in small capitals (Featured).), pin (The badge at the card's top-right corner, in the primary colour (New).), title (The heading under the media (title_tag:).), description (The muted paragraph under the title.), footer (The bottom row above a rule, its children spread to both ends (a byline and a reading time).), action (The bottom-right corner's control (a button or a link): it rises in while the card is hovered or has focus inside, unless reveal_on_hover: false.).
- PART `cult-ui-cutout-card` - The card: its surface, border and shadow; the shadow deepens while hovered or focused within | vars: --cult-ui-cutout-card-shadow (the shadow at rest); --cult-ui-cutout-card-shadow-lit (the shadow while hovered or focused within)
- PART `cult-ui-cutout-card-media` - The box across the top that holds the image, the overlay, the strip and the pin
- PART `cult-ui-cutout-card-image` - The image, covering the media; it zooms while the card is hovered or focused within
- PART `cult-ui-cutout-card-overlay` - The wash of the background up from the media's bottom edge
- PART `cult-ui-cutout-card-inset-label` - The strip at the media's bottom-left corner
- PART `cult-ui-cutout-card-inset-label-text` - The strip's words
- PART `cult-ui-cutout-card-inset-label-corner` - One of the strip's two curved corners, in the card's colour
- PART `cult-ui-cutout-card-pin` - The badge at the card's top-right corner
- PART `cult-ui-cutout-card-pin-corner` - One of the pin's two curved corners, in the primary colour
- PART `cult-ui-cutout-card-content` - The body under the media; its children rise in one after another
- PART `cult-ui-cutout-card-title` - The heading
- PART `cult-ui-cutout-card-description` - The muted paragraph
- PART `cult-ui-cutout-card-body` - The block, between the description and the footer
- PART `cult-ui-cutout-card-footer` - The bottom row above a rule
- PART `cult-ui-cutout-card-action` - The bottom-right corner's control | states: data-reveal=hover|always (always - reveal_on_hover:)
- RULE: src: is the image across the top (alt: describes it; blank for decoration); media_class: sets its height (h-72 by default).
- RULE: with_inset_label is a short word at the media's bottom-left corner (Featured), with_pin a short badge at the top-right (New).
- RULE: with_title, with_description, the block and with_footer fill the body in that order; the footer is a row spread to both ends above a rule.
- RULE: with_action sits at the bottom-right corner and shows while the card is hovered or has focus inside; reveal_on_hover: false shows it always. Put a button or a link in it.
