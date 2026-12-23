# community_liquid_glass_badge - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_badge (`liquid_glass_badge`)

Class: Community::LiquidGlassBadge::Component - BEM block `community-liquid_glass_badge`.
- `dot_class:` (string) - The separator's colour, as a bg-* class (the word's colour when unset).
- `speed:` (float) - default 0.4 - How many times the word passes each second at rest.
- `tint:` (float) - default 0.82 - How much of the badge's colour covers what lies behind it, 0 to 1. At 0.6 or less the glass counts as clear and its rim mirrors the page around it.
- PART `liquid-glass-badge` - The badge: its colour and its word's, until the glass draws | states: data-liquid-glass-host (always - marks it as glass for other glass on the page); data-liquid-glass-ready (once the glass's first frame is drawn)
- PART `liquid-glass-badge-canvas` - The canvas the glass is drawn in, placed and sized by the engine
- PART `liquid-glass-badge-text` - The word, read once by a screen reader
- PART `liquid-glass-badge-flow` - The marquee's window, its edges faded: shown until the glass draws
- PART `liquid-glass-badge-marquee` - The word four times over, moving left
- PART `liquid-glass-badge-copy` - One word and the separator after it
- PART `liquid-glass-badge-word` - The word, in the marquee
- PART `liquid-glass-badge-dot` - The square between two words
- PART `liquid-glass-badge-still` - The word once, still and centred: shown under reduced motion
- WIRING root: `community--liquid-glass-badge` registers; values speed, tint
- WIRING canvas: `community--liquid-glass-badge` targets canvas
- WIRING text: `community--liquid-glass-badge` targets text
- WIRING dot: `community--liquid-glass-badge` targets dot
- RULE: The word is the content block, one short word: liquid_glass_badge { "New" }.
- RULE: Colour it with classes: a bg-* class is the glass, a text-* class the word; dot_class: is the separator's bg-*.
- RULE: Place it with a position class on a positioned parent (relative): hovering that parent speeds the flow.
- RULE: One per view: the word moves, so it never carries a count or a status that must be read at a glance.
