# community_astryx_component_overlay - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_overlay (`astryx_component_overlay`)

Class: Community::AstryxComponentOverlay::Component - BEM block `community-astryx_component_overlay`.
- `align:` (symbol) - one of start|center|end, default "end" - Where the scrim's content sits: start, center or end.
- `open:` (any) - default nil - true shows the scrim and false hides it (inert), over show_on; nil leaves it to show_on.
- `position:` (symbol) - one of fill|top|bottom, default "fill" - fill covers the container; top and bottom are strips that slide in.
- `scrim:` (any) - default "dark" - dark or light draws the tint and gives its content the matching scheme; false draws neither.
- `show_on:` (symbol) - one of always|hover|hover_or_focus|focus, default "always" - always, hover, hover_or_focus (an alias of hover) or focus: what reveals the scrim.
Slots: overlay (What sits on the scrim, in a column with an 8px gap.).
- PART `astryx-component-overlay` - The container: position: relative, clips the scrim and takes its first child's radius | states: data-reveal=always|open|closed|hover|focus (always - how the scrim shows); data-position=fill|top|bottom (always); data-align=start|center|end (always); data-scrim=dark|light|none (always); data-touch-toggle (set when a tap on the container toggles a hover scrim on a device that cannot hover)
- PART `astryx-component-overlay-scrim` - The scrim: absolute over the container, a flex column, inert while forced closed
- WIRING root: `community--astryx-component-overlay` registers; actions toggle on click, morphed on turbo:morph-element
- RULE: Fill overlay.with_overlay with short actions or labels that belong to the media; never put the only copy of information a person needs (a title, a price) in a hover or focus scrim, since a touch device shows it only after a tap.
- RULE: Give the container its width with a class (w-96, max-w-full); the scrim fills it and the container takes the radius of its first child.
- RULE: Name an action in the scrim for what it does ("Quick view"): Tab reaches it while the scrim is hidden.
