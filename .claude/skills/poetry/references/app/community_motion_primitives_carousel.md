# community_motion_primitives_carousel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_carousel (`motion_primitives_carousel`)

Class: Community::MotionPrimitivesCarousel::Component - BEM block `community-motion_primitives_carousel`.
Slot REQUIRED: with_item (at least one slide) - a call without it raises.
- `always_show_navigation:` (boolean) - default false - Keeps the buttons visible; otherwise they fade in on hover and focus.
- `disable_drag:` (boolean) - default false - Turns off paging by dragging the track.
- `indicator:` (boolean) - default true - Renders the row of dots below the slides.
- `initial_index:` (integer) - default 0 - The slide shown first, counting from 0.
- `label:` (string) - The carousel region's accessible name (default "Carousel").
- `navigation:` (boolean) - default true - Renders the previous and next buttons beside the frame.
Slots: items (Declares one slide. The content block is required; classes: sizes the slide (basis-full default).; many; with_item yields NOTHING to the block - no |param|, write content directly; with_item keywords: classes: ONLY; with_item REQUIRES a content block (the slide)).
- PART `motion-primitives-carousel` - The role=region root
- PART `motion-primitives-carousel-viewport` - The overflow-hidden frame
- PART `motion-primitives-carousel-drag` - The layer a drag moves | states: data-dragging (a drag is under way)
- PART `motion-primitives-carousel-content` - The track, offset by --motion-primitives-carousel-offset (a percentage)
- PART `motion-primitives-carousel-item` - One role=group slide
- PART `motion-primitives-carousel-navigation` - The previous and next buttons, wider than the frame
- PART `motion-primitives-carousel-previous` - The previous button | states: disabled on the first slide
- PART `motion-primitives-carousel-next` - The next button | states: disabled on the last slide
- PART `motion-primitives-carousel-indicator` - The row of dots
- PART `motion-primitives-carousel-dot` - One dot | states: data-active (the current slide)
- WIRING root: `community--motion-primitives-carousel` registers; values index, draggable
- WIRING viewport: `community--motion-primitives-carousel` targets viewport
- WIRING drag: `community--motion-primitives-carousel` targets drag
- WIRING content: `community--motion-primitives-carousel` targets track
- WIRING item: `community--motion-primitives-carousel` targets item
- WIRING previous: `community--motion-primitives-carousel` actions previous on click; targets previous
- WIRING next: `community--motion-primitives-carousel` actions next on click; targets next
- WIRING dot: `community--motion-primitives-carousel` actions go on click; targets dot
- RULE: Declare slides with with_item; classes: sizes a slide (basis-full default, basis-1/3 for three in view).
- RULE: The buttons sit outside the frame (12.5% each side): leave the carousel gutter room.
- RULE: Dragging is a shortcut; the buttons and dots page it too.
