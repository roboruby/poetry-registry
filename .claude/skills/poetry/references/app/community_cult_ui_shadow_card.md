# community_cult_ui_shadow_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_shadow_card (`cult_ui_shadow_card`)

Class: Community::CultUiShadowCard::Component - BEM block `community-cult_ui_shadow_card`.
- `bevel:` (boolean) - default true - The two bars along the right and bottom edges; false omits them.
- `bevel_class:` (string) - Classes merged onto both bars of the bevel, for thickness (w-2 and h-2 by default) or colour.
Slots: backdrops (A layer behind the content (a gradient or an image): class: positions and paints it, other attributes ride onto it, the block is its content.; many; with_backdrop yields NOTHING to the block - no |param|, write content directly), glows (A blurred light on the card (blur-xl, a rounded shape, a colour): class: places and paints it, other attributes ride onto it.; many; with_glow yields NOTHING to the block - no |param|, write content directly), vertical_text (Text set top to bottom and turned half a turn, so it reads upward; class: positions it.; with_vertical_text yields NOTHING to the block - no |param|, write content directly), footer (A row at the bottom-left corner (bottom-6 left-6), its children aligned to the end; class: merges into it.; with_footer yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-shadow-card` - The card: a clipped, rounded box that holds the layers
- PART `cult-ui-shadow-card-backdrop` - A layer behind the content, rendered for each with_backdrop
- PART `cult-ui-shadow-card-glow` - A blurred light, rendered for each with_glow
- PART `cult-ui-shadow-card-vertical-text` - The vertical text, rendered when with_vertical_text is given
- PART `cult-ui-shadow-card-footer` - The row at the bottom-left corner, rendered when with_footer is given
- PART `cult-ui-shadow-card-bevel` - The bevel over the card, aria-hidden; sets --cult-ui-shadow-card-bevel, the bars' colour | vars: --cult-ui-shadow-card-bevel (the colour of both bars (black by default))
- PART `cult-ui-shadow-card-bevel-side` - The bar along the right edge
- PART `cult-ui-shadow-card-bevel-base` - The bar along the bottom edge
- PART `cult-ui-shadow-card-pixel-gradient` - A grid of colour cells made by card.pixel_gradient
- PART `cult-ui-shadow-card-pixel-row` - One row of the grid
- PART `cult-ui-shadow-card-pixel-cell` - One colour cell
- RULE: Give the card its size and background as classes (class: "h-105 w-70 bg-card"); layers are absolute, so give each a position (inset-0, top-20 left-6).
- RULE: with_backdrop and with_glow may be called any number of times, with_vertical_text and with_footer once; each takes class: and other attributes, and the block is its content.
- RULE: card.pixel_gradient(colors:, class:) is called inside the block: colors: is rows of CSS colour strings and the default is the pastel mesh. Give it a height through class: or its parent.
- RULE: bevel: false drops the bevel; bevel_class: lands on both bars (thickness, colour).
