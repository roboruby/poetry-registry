# community_cult_ui_dock - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_dock (`cult_ui_dock`)

Class: Community::CultUiDock::Component - BEM block `community-cult_ui_dock`.
Slot REQUIRED: with_card (at least one card) - a call without it raises.
- `label:` (string) - default "Dock" - The dock's accessible name.
Slots: items (The dock's contents, in order: with_card (src:, label:, class: for the card's column, and the open icon as the block) and with_divider (a rule that drags up and down).; many; types card|divider - one with_<type> setter each, options as keywords; with_card yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-dock` - The wrapper placing the bar at the bottom centre of its container
- PART `cult-ui-dock-item` - One card's column: the card, and the dot under it while it is open
- PART `cult-ui-dock-card` - The square card button; aria-pressed is true while it is open, and it then bounces and shows its open icon
- PART `cult-ui-dock-inner` - The card's clipped face
- PART `cult-ui-dock-glow` - The blurred copy of the image laid over the face
- PART `cult-ui-dock-image` - The image as a small round chip, hidden while the card is open
- PART `cult-ui-dock-open` - The open icon, shown in place of the image while the card is open
- PART `cult-ui-dock-dot` - The dot under an open card
- PART `cult-ui-dock-rule` - The divider's thin line
- WIRING root: `community--cult-ui-dock` registers; actions morphed on turbo:morph-element
- WIRING card: `community--cult-ui-dock` actions toggle on click; targets card
- RULE: The dock is absolutely placed at the bottom centre of its container: give that container position (relative) and a height, with room above the dock for the cards to grow and bounce.
- RULE: Each with_card is one button: src: is its image, label: its accessible name, and the block its open icon, shown in place of the image while the card is open. with_divider separates groups.
