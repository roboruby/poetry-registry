# community_astryx_component_carousel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_carousel (`astryx_component_carousel`)

Class: Community::AstryxComponentCarousel::Component - BEM block `community-astryx_component_carousel`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `buttons:` (boolean) - default true - Shows the previous and next pills where the row can scroll.
- `edge_fade:` (boolean) - default true - Fades an edge the row can scroll past.
- `gap:` (float) - one of 0|0.5|1|1.5|2|3|4, default 1 - The space between items: a step of the spacing scale (0, 0.5, 1, 1.5, 2, 3 or 4).
- `label:` (string) - Names the region for assistive technology; "Carousel" when left out.
- `looping:` (boolean) - default false - A press past an edge goes to the other end, and both pills stay while the row overflows.
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - A gutter inside both ends of the row, which the snap stops honour: a step of the spacing scale (0 to 6, 8 or 10).
- `snap:` (boolean) - default false - Snaps each item to the start edge; a press lands on a stop.
Slots: items (One item of the row, as the block; it keeps its own width.; many; with_item yields NOTHING to the block - no |param|, write content directly).
- PART `astryx-component-carousel` - The wrapper round Poetry's carousel and the pills; the controller rides here | states: data-fade=start|end|both (the edges the row can scroll past); data-edge-fade (set when edge_fade: is on); data-snap (set when snap: is on)
- PART `astryx-component-carousel-controls` - The layer over the row that holds the two pills
- PART `astryx-component-carousel-previous` - The start pill; inert while there is nothing before the view
- PART `astryx-component-carousel-next` - The end pill; inert while there is nothing after the view
- WIRING root: `community--astryx-component-carousel` registers; values looping, snap; actions morphed on turbo:morph-element
- WIRING start: `community--astryx-component-carousel` targets start
- WIRING end: `community--astryx-component-carousel` targets end
- WIRING previous: `community--astryx-component-carousel` actions previous on click
- WIRING next: `community--astryx-component-carousel` actions next on click
- RULE: Declare each item with with_item { ... }: an item keeps its own width, so size what is in it (w-50, min-w-50).
- RULE: label: names the region ("Feature cards"); it is "Carousel" when left out.
- RULE: gap: (1 when left out) and padding: take steps of the spacing scale.
- RULE: buttons: false drops the pills, edge_fade: false the fades; snap: true snaps items to the start edge; looping: true wraps a press past an edge to the other end.
