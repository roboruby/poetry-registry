# community_magicui_bento_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_bento_grid (`magicui_bento_grid`)

Class: Community::MagicuiBentoGrid::Component - BEM block `community-magicui_bento_grid`.
Slot REQUIRED: with_card (at least one card) - a call without it raises.
Slots: cards (One feature card: name:, description:, icon: (a lucide name), href: and cta: (the link's text), class: for its place in the grid; the block, if any, is its background.; many; with_card yields NOTHING to the block - no |param|, write content directly).
- PART `magicui-bento-grid` - The three-column grid with fixed-height rows
- PART `magicui-bento-grid-card` - One card, spanning three columns unless its class: says otherwise
- PART `magicui-bento-grid-card-background` - The card's background block, behind the text
- PART `magicui-bento-grid-card-content` - The icon, name and description, lifted on hover from lg
- PART `magicui-bento-grid-card-name` - The feature's name, a heading
- PART `magicui-bento-grid-card-description` - The feature's description
- PART `magicui-bento-grid-card-cta-inline` - The call to action under the text, below lg
- PART `magicui-bento-grid-card-cta` - The call to action from lg, sliding up from the bottom edge on hover or focus
- PART `magicui-bento-grid-card-overlay` - The faint wash over the card on hover
- RULE: Every card spans the grid's three columns; lay them out with each card's class: (lg:col-span-1, lg:col-span-2, lg:row-start-1 lg:row-end-3, ...) so a phone still stacks them.
- RULE: The card's block is its background, drawn behind the text: position it absolute and keep it decorative (no controls the reader needs); the text sits on the card's own surface at the bottom.
- RULE: Rows are 22rem tall by default; class: on the grid (auto-rows-[18rem]) changes it.
