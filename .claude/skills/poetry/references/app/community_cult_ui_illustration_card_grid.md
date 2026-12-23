# community_cult_ui_illustration_card_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_illustration_card_grid (`cult_ui_illustration_card_grid`)

Class: Community::CultUiIllustrationCardGrid::Component - BEM block `community-cult_ui_illustration_card_grid`.
- `card_class:` (string) - default nil - Classes added to every card.
- `content_class:` (string) - default nil - Classes added to every card's text block.
- `description_class:` (string) - default nil - Classes added to every description.
- `illustration_class:` (string) - default nil - Classes added to every illustration area.
- `title_class:` (string) - default nil - Classes added to every title.
Slots: items (One card: title:, description:, class:, content_class:, title_class:, description_class: and illustration_class:; the block is its illustration.; many; with_item yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-illustration-card-grid` - The bordered grid
- PART `cult-ui-illustration-card-grid-item` - One card
- PART `cult-ui-illustration-card-grid-content` - A card's title and description
- PART `cult-ui-illustration-card-grid-title` - A card's heading
- PART `cult-ui-illustration-card-grid-description` - A card's description
- PART `cult-ui-illustration-card-grid-illustration` - The illustration area at the card's foot
- RULE: Each with_item takes title:, description: and its illustration as the block; give none and the three gateway cards render.
- RULE: card_class:, content_class:, title_class:, description_class: and illustration_class: reach every card; the same names on an item reach that card, and class: on an item reaches its card.
