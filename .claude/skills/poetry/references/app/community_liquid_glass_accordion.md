# community_liquid_glass_accordion - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_accordion (`liquid_glass_accordion`)

Class: Community::LiquidGlassAccordion::Component - BEM block `community-liquid_glass_accordion`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `variant:` (symbol) - one of pills|tiles, default "pills", required - :pills grow into cards; :tiles part to let one open, for questions and answers.
- `blur:` (float) - default 10.25 - How much the page behind the glass is frosted, in px.
- `bounce:` (boolean) - default true - Tiles: the height goes a little past its size before it settles.
- `collapsible:` (boolean) - default true - Whether the open item can close; false keeps one open (one at a time).
- `disabled:` (boolean) - default false - Stops every item from opening or closing.
- `list_class:` (string) - Pills: classes for the column the pills stand in.
- `list_label:` (string) - Pills: the accessible name of the list of pills.
- `multiple:` (boolean) - default false - Lets several items stay open at once.
- `open:` (any) - The value (or list of values) of the items rendered open.
- `optics:` (any) - Fine tuning of the glass, the core's optics: with snake_case keys (border_color:, border_alpha:, refraction:, dark: { ... }), merged over the accordion's own.
- `tempo:` (symbol) - one of default|quick - :quick grows a card in 0.3 s and shrinks it in 0.25, and moves the tiles on a stiffer spring; the page's tempo (data-liquid-glass-tempo) when unset.
- `tint:` (float) - default 0.6 - How much tint covers the page behind the glass, 0 to 1.
Slots: items (One item: value: (its key in open:), title: (the label's text or markup), disabled: and a block of content; class: and other keywords land on the pill or the tile.; many; with_item yields NOTHING to the block - no |param|, write content directly), previous_button (Pills: a button that opens the item above the open one (label: names it, class: places it).), next_button (Pills: a button that opens the item below the open one (label: names it, class: places it).), close_button (Pills: a button that closes the open card and returns focus to its pill.).
- PART `liquid-glass-accordion` - The accordion: the step and close buttons and the list (pills), or the tiles | states: data-variant=pills|tiles (always - variant:); data-liquid-glass-tempo=default|quick (tempo: given) | vars: --liquid-glass-accordion-tint (the frosted look's tint (tint:)); --liquid-glass-accordion-blur (the frosted look's blur (blur:)); --liquid-glass-accordion-clip (a moving pill's size, which cuts its label and card)
- PART `liquid-glass-accordion-control` - The span round a step or close button: shown while a card is open | states: data-shown (a card is open)
- WIRING root: `community--liquid-glass-accordion` registers; values variant, bounce
- RULE: Items via with_item(value:, title:) { content }; value names the item in open:.
- RULE: variant: :pills (the default) opens each pill into a card; variant: :tiles is a block of tiles for questions and answers, with no buttons.
- RULE: Pills only: with_previous_button, with_next_button and with_close_button render the step and close buttons, which show while a card is open; place them with class:.
- RULE: Put the accordion over something (a picture, a coloured section): its glass bends the page behind it.
