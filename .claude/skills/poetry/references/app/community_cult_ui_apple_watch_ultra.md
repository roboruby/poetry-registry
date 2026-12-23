# community_cult_ui_apple_watch_ultra - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_apple_watch_ultra (`cult_ui_apple_watch_ultra`)

Class: Community::CultUiAppleWatchUltra::Component - BEM block `community-cult_ui_apple_watch_ultra`.
- PART `cult-ui-apple-watch-ultra` - The watch, 380px wide at most and never wider than its container; its box holds the band and the crown | states: data-open (a complication's reading is shown in place of the time); data-detail=uv|temp|compass|altitude (the reading shown last, kept while it fades out)
- PART `cult-ui-apple-watch-ultra-case` - The titanium case
- PART `cult-ui-apple-watch-ultra-crown` - The crown, a button that turns the compass ring 15 degrees
- PART `cult-ui-apple-watch-ultra-action` - The orange action button, which flashes the screen
- PART `cult-ui-apple-watch-ultra-screen` - The black screen | states: data-flash (the action button's flash, 200ms)
- PART `cult-ui-apple-watch-ultra-ring` - The compass ring; its turn is --cult-ui-apple-watch-ultra-turn on the root
- PART `cult-ui-apple-watch-ultra-clock` - The time in the middle of the face
- PART `cult-ui-apple-watch-ultra-complication` - A complication, a button that shows its reading | states: data-active (its reading is the one shown)
- PART `cult-ui-apple-watch-ultra-reading` - A complication's reading in the middle of the face | states: data-active (the reading shown)
- WIRING root: `community--cult-ui-apple-watch-ultra` registers
- WIRING screen: `community--cult-ui-apple-watch-ultra` targets screen
- WIRING center: `community--cult-ui-apple-watch-ultra` targets center
- WIRING clock: `community--cult-ui-apple-watch-ultra` targets clock
- WIRING reading: `community--cult-ui-apple-watch-ultra` targets reading
- WIRING value: `community--cult-ui-apple-watch-ultra` targets figure
- WIRING complication: `community--cult-ui-apple-watch-ultra` actions show on click; targets complication
- WIRING crown: `community--cult-ui-apple-watch-ultra` actions turn on click
- WIRING action: `community--cult-ui-apple-watch-ultra` actions flash on click
- RULE: The watch takes no content and no options: the time, the date and the four readings are the original's.
- RULE: It is 380 px wide at most and never wider than its container; its box holds the band (80 px above and below the case) and the crown. A width class (w-80) sizes it.
