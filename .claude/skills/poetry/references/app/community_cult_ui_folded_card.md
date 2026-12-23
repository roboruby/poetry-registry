# community_cult_ui_folded_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_folded_card (`cult_ui_folded_card`)

Class: Community::CultUiFoldedCard::Component - BEM block `community-cult_ui_folded_card`.
- `columns:` (integer) - default 4 - How many columns the preview's dashed grid divides it into (one line fewer).
- `href:` (string) - Makes the whole card a link to this address; without it the card is a plain block.
- `rows:` (integer) - default 4 - How many rows the preview's dashed grid divides it into (one line fewer).
- `title_tag:` (symbol) - one of h1|h2|h3|h4|h5|h6, default "h3" - The title's heading element.
Slots: preview (The picture area, 228px tall in the muted colour over a dashed grid; anything goes in it.), title (The footer's heading (title_tag:).), badge (A small pill in the primary colour beside the title.), description (The muted paragraph under the title, clamped to three lines.).
- PART `cult-ui-folded-card` - The card: clipped to the folded shape, centred and at most 24rem wide
- PART `cult-ui-folded-card-fold` - The square in the cut corner, in the muted colour with a border on its left and bottom
- PART `cult-ui-folded-card-link` - The card's surface: a link with href:, a block without
- PART `cult-ui-folded-card-border` - The one-pixel ring in the border colour that follows the folded shape
- PART `cult-ui-folded-card-preview` - The picture area, 228px tall
- PART `cult-ui-folded-card-grid` - The dashed lines behind the preview's content
- PART `cult-ui-folded-card-grid-rows` - The column of row slices
- PART `cult-ui-folded-card-grid-columns` - The row of column slices
- PART `cult-ui-folded-card-line-row` - One horizontal slice of the grid; all but the first have a dashed top edge
- PART `cult-ui-folded-card-line-column` - One vertical slice of the grid; all but the first have a dashed left edge
- PART `cult-ui-folded-card-footer` - The area under the preview, over a rule
- PART `cult-ui-folded-card-heading` - The row holding the title and the badge
- PART `cult-ui-folded-card-title` - The heading
- PART `cult-ui-folded-card-badge` - The pill beside the title
- PART `cult-ui-folded-card-description` - The muted paragraph
- PART `cult-ui-folded-card-tail` - A speech-bubble tail drawn by chat_tail
- RULE: href: makes the whole card a link; without it the card is a plain block. Never put another link or button in the card.
- RULE: with_preview holds the picture over the dashed grid (rows: and columns: set its lines, 4 by 4 by default) and is 228px tall.
- RULE: with_title, with_badge and with_description fill the footer; the description stops at three lines.
- RULE: chat_tail(side:, light:, class:) draws a speech-bubble tail inside a preview: place it with class: over a bubble's corner.
