# community_astryx_component_citation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_citation (`astryx_component_citation`)

Class: Community::AstryxComponentCitation::Component - BEM block `community-astryx_component_citation`.
- `number:` (integer) - required - The source's number; it names the source, and is the number variant's text.
- `source:` (any) - required - A hash: title:, url:, src: (an image address) and icon: (a Lucide icon name; src wins over nothing, icon wins over src).
- `variant:` (symbol) - default "label" - label (the title in a pill) or number (a numbered circle).
- PART `astryx-component-citation` - The citation: a link (<a>) or an inert <span>; for the number variant a wrapper round Poetry's citation
- PART `astryx-component-citation-icon-wrap` - The circle at the label's start that holds the icon or image
- PART `astryx-component-citation-image` - The source's image inside the circle
- PART `astryx-component-citation-text` - The label's title, cut with an ellipsis
- RULE: source: is a hash with title:, url:, src: (an image address the host serves) and icon: (a Lucide icon name); number: is the source's number, as its list shows it.
- RULE: variant: :label (the default) is a titled pill; :number is a small numbered circle for inside a sentence.
- RULE: The component takes no content block; the visible text is source[:title].
