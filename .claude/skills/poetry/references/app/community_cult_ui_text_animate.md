# community_cult_ui_text_animate - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_text_animate (`cult_ui_text_animate`)

Class: Community::CultUiTextAnimate::Component - BEM block `community-cult_ui_text_animate`.
- `type:` (symbol) - one of fade_in|fade_in_up|pop_in|shift_in_up|roll_in|whip_in|whip_in_up|calm_in_up, default "whip_in_up" - How the letters arrive: fade_in, fade_in_up, pop_in, shift_in_up, roll_in, whip_in, whip_in_up or calm_in_up.
- `text:` (string) - required - The heading's words.
- PART `cult-ui-text-animate` - The h2; data-type names the type, data-state is playing while the letters move
- PART `cult-ui-text-animate-text` - The words once, for screen readers
- PART `cult-ui-text-animate-word` - One word of a :roll_in or :whip_in heading, aria-hidden
- PART `cult-ui-text-animate-letter` - One letter, aria-hidden; a space is a no-break space
- WIRING root: `community--cult-ui-text-animate` registers; actions command on command
- RULE: text: is the heading's words and type: how the letters arrive; class: styles the six letter-by-letter types and is ignored by :roll_in and :whip_in, as in the original.
- RULE: To replay, give the heading an id: and a button commandfor: that id with command: "--replay", or data-cult-ui-text-animate-for: the id of the heading or of an element holding several.
