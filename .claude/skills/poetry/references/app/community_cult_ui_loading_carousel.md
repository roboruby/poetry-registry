# community_cult_ui_loading_carousel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_loading_carousel (`cult_ui_loading_carousel`)

Class: Community::CultUiLoadingCarousel::Component - BEM block `community-cult_ui_loading_carousel`.
- `aspect_ratio:` (symbol) - one of video|square|wide, default "video" - The picture's shape: :video (16:9), :square or :wide (2:1).
- `autoplay_interval:` (integer) - default 4500 - How long each tip shows before the next, in milliseconds.
- `background_gradient:` (boolean) - default false - Darkens the picture from its bottom, under the words.
- `background_tips:` (boolean) - default false - Puts each tip's words over its picture, and counts the tips under it.
- `label:` (string) - The carousel region's accessible name; "Tips" when blank.
- `show_indicators:` (boolean) - default true - Shows the row of bars, one per tip, each a button to its tip.
- `show_navigation:` (boolean) - default false - Shows previous and next buttons over the picture.
- `show_progress:` (boolean) - default true - Fills the current tip's bar over the interval and keeps the earlier ones full; false lights only the current bar.
- `text_position:` (symbol) - one of top|bottom, default "bottom" - Where background_tips: puts the words: :bottom or :top.
- `tips:` (any) - required - The tips, each { text:, image:, url: }: image is the picture's URL, url: (optional) links the words, in a new tab.
- PART `cult-ui-loading-carousel` - The box: muted, rounded, its shadow and its rise on load in the item's stylesheet | states: data-gliding (present while the controller glides the carousel to a tip (snapping is off))
- PART `cult-ui-loading-carousel-frame` - The rounded clip round the pictures and the row under them
- PART `cult-ui-loading-carousel-stage` - Poetry's carousel and the buttons over it
- PART `cult-ui-loading-carousel-slide` - One tip's picture, in the aspect_ratio: shape
- PART `cult-ui-loading-carousel-image` - The picture, covering the slide
- PART `cult-ui-loading-carousel-gradient` - background_gradient:'s darkening over the picture
- PART `cult-ui-loading-carousel-tip` - background_tips:'s words over the picture, at its bottom or top
- PART `cult-ui-loading-carousel-tip-link` - The words over the picture, as a link to the tip's url
- PART `cult-ui-loading-carousel-tip-text` - The words over the picture
- PART `cult-ui-loading-carousel-previous` - The previous button over the picture
- PART `cult-ui-loading-carousel-next` - The next button over the picture
- PART `cult-ui-loading-carousel-footer` - The muted row under the pictures
- PART `cult-ui-loading-carousel-row` - The bars and the words, stacked, or side by side with background_tips:
- PART `cult-ui-loading-carousel-indicators` - The bars, one per tip
- PART `cult-ui-loading-carousel-indicator` - One tip's bar, a button to that tip | states: data-state=complete|current|upcoming (always)
- PART `cult-ui-loading-carousel-track` - A bar's faint track
- PART `cult-ui-loading-carousel-fill` - A bar's fill: full for earlier tips, filling for the current one
- PART `cult-ui-loading-carousel-caption` - The current tip's words or count, read out when a press changes them
- PART `cult-ui-loading-carousel-words` - The box the words under the picture sit in
- PART `cult-ui-loading-carousel-link` - One tip's words under the picture, a link to its url; hidden unless it is current
- PART `cult-ui-loading-carousel-text` - One tip's words under the picture; hidden unless it is current
- PART `cult-ui-loading-carousel-count` - background_tips:'s "Tip N/M" for one tip; hidden unless it is current
- PART `cult-ui-loading-carousel-chevron` - The chevron after the count
- WIRING root: `community--cult-ui-loading-carousel` registers; values interval, progress; actions keydown on keydown, morphed on turbo:morph-element
- WIRING indicator: `community--cult-ui-loading-carousel` actions go on click; targets indicator
- WIRING fill: `community--cult-ui-loading-carousel` targets fill
- WIRING caption: `community--cult-ui-loading-carousel` targets caption
- WIRING words: `community--cult-ui-loading-carousel` targets words
- WIRING previous: `community--cult-ui-loading-carousel` actions previous on click
- WIRING next: `community--cult-ui-loading-carousel` actions next on click
- RULE: tips: is a list of { text:, image:, url: } hashes: image is the picture's URL (never bundled), url: is optional and makes the words a link that opens in a new tab.
- RULE: The carousel moves itself every autoplay_interval: ms (4500) while motion is on and it is on screen; it wraps back to the first tip after the last. There is no pause control.
- RULE: For a shuffled order pass tips.shuffle; the component keeps the order it is given.
- RULE: Listen for community--cult-ui-loading-carousel:change (detail { index }) in place of a callback.
