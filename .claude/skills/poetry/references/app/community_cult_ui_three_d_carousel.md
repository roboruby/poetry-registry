# community_cult_ui_three_d_carousel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_three_d_carousel (`cult_ui_three_d_carousel`)

Class: Community::CultUiThreeDCarousel::Component - BEM block `community-cult_ui_three_d_carousel`.
- `images:` (any) - required - The pictures, each { src:, alt: }: the picture's address and its alternative text, which names its face.
- `label:` (string) - The carousel's name for screen readers; "Photo carousel" when blank.
- PART `cult-ui-three-d-carousel` - The box, 500 px tall, that clips the cylinder; a region named by label:
- PART `cult-ui-three-d-carousel-stage` - Centres the cylinder and gives it its perspective
- PART `cult-ui-three-d-carousel-cylinder` - The ring the faces sit on; a drag turns it
- PART `cult-ui-three-d-carousel-face` - A picture's face: a button that opens the picture
- PART `cult-ui-three-d-carousel-image` - The picture on a face, a rounded square that clears from a blur as it enters
- PART `cult-ui-three-d-carousel-overlay` - The modal dialog that shows the pressed picture; a press or Escape closes it | states: data-closing (shrinking away before it closes)
- PART `cult-ui-three-d-carousel-picture` - The open picture, at its own size, easing up from half
- PART `cult-ui-three-d-carousel-close` - The dialog's close button, for screen readers
- PART `cult-ui-three-d-carousel-template` - The open picture's markup, cloned when a face is pressed
- WIRING root: `community--cult-ui-three-d-carousel` registers
- WIRING cylinder: `community--cult-ui-three-d-carousel` targets cylinder
- WIRING face: `community--cult-ui-three-d-carousel` actions open on click, step on keydown, bring on focus; targets face
- WIRING overlay: `community--cult-ui-three-d-carousel` actions close on click; targets overlay
- WIRING template: `community--cult-ui-three-d-carousel` targets template
- RULE: images: is a list of { src:, alt: } hashes: src is the picture's address (never bundled), alt the words a screen reader says for it, which also name its face. The original shows fourteen; the ring's size stays the same, so fewer pictures make wider faces.
- RULE: The box is 500 px tall and as wide as its container; class: changes the height (h-96).
- RULE: Dragging turns it; pressing a picture opens it in a modal panel that Escape or a press closes. label: names the carousel for screen readers.
