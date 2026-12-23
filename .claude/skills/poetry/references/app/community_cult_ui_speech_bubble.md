# community_cult_ui_speech_bubble - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_speech_bubble (`cult_ui_speech_bubble`)

Class: Community::CultUiSpeechBubble::Component - BEM block `community-cult_ui_speech_bubble`.
- `show_cursor:` (boolean) - default true - The pulsing block after the text.
- PART `cult-ui-speech-bubble` - The bubble's outer box, with the right margin that leaves room for the tail
- PART `cult-ui-speech-bubble-body` - The pill, in the foreground colour
- PART `cult-ui-speech-bubble-tail` - The curved tail at the pill's lower right edge; hidden from assistive technology
- PART `cult-ui-speech-bubble-text` - The words, in the page's background colour
- PART `cult-ui-speech-bubble-cursor` - The pulsing block after the words, from the medium breakpoint up
- RULE: The block is the bubble's words, kept short; it renders inside an h1, so a page with its own h1 passes it no heading.
- RULE: show_cursor: false drops the pulsing block after the text.
