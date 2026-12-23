# community_cult_ui_feature_carousel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_feature_carousel (`cult_ui_feature_carousel`)

Class: Community::CultUiFeatureCarousel::Component - BEM block `community-cult_ui_feature_carousel`.
- `alt:` (string) - required - The alternative text of every picture.
- `label:` (string) - The card button's accessible name; "Next feature" when blank.
- `steps:` (any) - required - The four steps, each { title:, description:, images:, name: }: steps 1 and 2 take two images, steps 3 and 4 one; an image is a URL or { src:, class: }.
- PART `cult-ui-feature-carousel` - The root: the glow behind the card follows the pointer here | vars: --cult-ui-feature-carousel-direction (the card gradient's direction (to bottom)); --cult-ui-feature-carousel-from (the gradient's first colour); --cult-ui-feature-carousel-to (the gradient's last colour); --cult-ui-feature-carousel-x (the pointer's distance from the left, written by the controller); --cult-ui-feature-carousel-y (the pointer's distance from the top, written by the controller)
- PART `cult-ui-feature-carousel-surface` - The dark card: its gradient, border and corners; it clips the pictures
- PART `cult-ui-feature-carousel-body` - The card's padded box, 450 px tall at least
- PART `cult-ui-feature-carousel-texts` - The steps' words; it is read out when the button changes the step
- PART `cult-ui-feature-carousel-text` - One step's title and description, hidden unless it is the step shown | states: data-state (leaving while it goes out)
- PART `cult-ui-feature-carousel-title` - A step's title
- PART `cult-ui-feature-carousel-description` - A step's description
- PART `cult-ui-feature-carousel-media` - One step's pictures, hidden unless it is the step shown | states: data-state (leaving while they go out); data-step (the step, 1 to 4)
- PART `cult-ui-feature-carousel-layout` - Steps 1 and 2: the box their two pictures are placed in
- PART `cult-ui-feature-carousel-showcase` - Step 4: the centred box its picture sits in
- PART `cult-ui-feature-carousel-image` - A picture, placed by its step | states: data-preset=slide-in-left|slide-in-right|fade-in-scale (always); data-delayed (present on a step's second picture, which comes in 0.1 s later)
- PART `cult-ui-feature-carousel-progress` - The band along the top that holds the progress pills
- PART `cult-ui-feature-carousel-nav` - The progress navigation
- PART `cult-ui-feature-carousel-list` - The list of steps
- PART `cult-ui-feature-carousel-step` - A step's pill; the current one is full size, the rest smaller and faded | states: data-state=completed|current|upcoming (always)
- PART `cult-ui-feature-carousel-row` - A pill's dot and name
- PART `cult-ui-feature-carousel-dot` - The step's dot: its number, or a check once it is done
- PART `cult-ui-feature-carousel-check` - The check a done step's dot shows
- PART `cult-ui-feature-carousel-check-icon` - The check's glyph
- PART `cult-ui-feature-carousel-number` - The step's number
- PART `cult-ui-feature-carousel-step-name` - The step's name
- PART `cult-ui-feature-carousel-next` - The button over the whole card: it shows the next step
- WIRING root: `community--cult-ui-feature-carousel` registers
- WIRING texts: `community--cult-ui-feature-carousel` targets texts
- WIRING text: `community--cult-ui-feature-carousel` targets text
- WIRING media: `community--cult-ui-feature-carousel` targets media
- WIRING step: `community--cult-ui-feature-carousel` targets step
- WIRING next: `community--cult-ui-feature-carousel` actions next on click
- RULE: steps: is exactly four hashes { title:, description:, images:, name: }: steps 1 and 2 take two images, steps 3 and 4 one. An image is a URL string, or { src:, class: } where the class merges onto its place.
- RULE: alt: is the one alternative text every picture carries. name: defaults to "Step N".
- RULE: The card's gradient is the custom properties --cult-ui-feature-carousel-direction, -from and -to, set with a class on the root (class: "[--cult-ui-feature-carousel-direction:to_top_right]").
- RULE: The card advances itself every three seconds while motion is on and on every press of its button; there is no pause control and no option for the interval.
