# community_cult_ui_typewriter - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_typewriter (`cult_ui_typewriter`)

Class: Community::CultUiTypewriter::Component - BEM block `community-cult_ui_typewriter`.
- `base_text:` (string) - default "" - The text typed once, before the loop; it stays on the line.
- `delay:` (float) - default 1 - Seconds before the base text starts to type; the loop starts that many seconds plus one after it ends.
- `texts:` (any) - default [] - The texts that loop after the base text; blank loops the original's seven.
- PART `cult-ui-typewriter` - The line: an inline span
- PART `cult-ui-typewriter-reader` - The base text and the first text for screen readers, visually hidden
- PART `cult-ui-typewriter-display` - The visible text, typed by the controller; aria-hidden
- PART `cult-ui-typewriter-cursor` - The blinking bar after the text; aria-hidden
- WIRING root: `community--cult-ui-typewriter` registers; values base, texts, delay
- WIRING display: `community--cult-ui-typewriter` targets display
- RULE: texts: is the list that loops after base_text; blank gives the original's seven texts. The server renders base_text and the first text, finished; the controller types them from nothing when motion is on.
- RULE: delay: is seconds. The base text types after delay, the loop starts delay + 1 seconds after that, and each text takes four seconds (type, hold, delete, hold).
