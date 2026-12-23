# community_kibo_ui_deck - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_deck (`kibo_ui_deck`)

Class: Community::KiboUiDeck::Component - BEM block `community-kibo_ui_deck`.
- `animate_on_index_change:` (boolean) - default true - Whether an index set from outside plays the top card's exit first.
- `cards_class:` (string) - Classes for the box the cards share, such as aspect-[4/5] for a deck given only a width.
- `index:` (integer) - default 0 - The card on top, counting from 0; the number of cards (or more) renders the empty deck.
- `index_change_direction:` (symbol) - one of left|right, default "left" - Which way that exit goes: :left or :right.
- `label:` (string) - The deck's accessible name; "Cards" when blank.
- `perspective:` (integer) - default 1000 - The cards' perspective, in pixels.
- `scale:` (float) - default 0.05 - How much smaller each card beneath is than the one above it.
- `stack_size:` (integer) - default 3 - How many cards show, the top one included (1 to 10).
- `threshold:` (integer) - default 150 - Pixels of pointer travel past which a released card is swiped away.
Slots: items (One card, the first on top. The block is the card's content; options (class:, data:) go on the card's surface, a bordered card centring what it holds.; many; with_item yields NOTHING to the block - no |param|, write content directly), empty (What shows beneath the cards once every one is gone: a dashed box holding the block, or "No more cards" without one. Options (class:) go on the box.; with_empty yields NOTHING to the block - no |param|, write content directly).
- PART `kibo-ui-deck` - The focusable group the cards stack in; ArrowLeft and ArrowRight swipe the top card | states: data-empty (every card has been swiped away) | vars: --kibo-ui-deck-step (scale:, the step between one card and the next); --kibo-ui-deck-fade (how far past the threshold the dragged card fades out, in pixels)
- PART `kibo-ui-deck-cards` - The box the cards share | vars: --kibo-ui-deck-perspective (perspective:)
- PART `kibo-ui-deck-card` - One card's place in the stack, the element a drag moves | states: data-top (the card on top, the one that takes the pointer); data-depth (its place beneath the top card, 0 on top); data-dragging (the card is being dragged); data-leaving=left|right (it is flying off, which way); data-rising (the card beneath one that leaves, growing to the top) | vars: --kibo-ui-deck-x (the card's offset in pixels, a number: the tilt and the fade follow it); --kibo-ui-deck-depth (its place beneath the top card)
- PART `kibo-ui-deck-item` - The card's surface, holding with_item's content
- PART `kibo-ui-deck-empty` - The dashed box beneath the cards that shows once every card is gone
- WIRING root: `community--kibo-ui-deck` registers; values index, threshold, stack_size, scale, perspective, animate, direction; actions key on keydown
- WIRING cards: `community--kibo-ui-deck` targets cards
- WIRING card: `community--kibo-ui-deck` targets card
- WIRING empty: `community--kibo-ui-deck` targets empty
- RULE: Each with_item is one card, the first on top; its options (class:, data:) go on the card's surface. with_empty (no block for "No more cards") shows once every card is gone.
- RULE: Size the deck with class: (a width and a height, or a width and an aspect); the cards fill it. cards_class: sizes the box the cards share when the deck is given only a width.
- RULE: Listen for community--kibo-ui-deck:swipe (detail { index, direction }) to record a choice and community--kibo-ui-deck:change (detail { index }) for the card now on top.
- RULE: Buttons that move the deck carry data-kibo-ui-deck-for: the deck's id, and data-kibo-ui-deck-direction: left or right; give the deck an id: for them.
