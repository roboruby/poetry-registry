# community_assistant_ui_elements_streaming_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_streaming_text (`assistant_ui_elements_streaming_text`)

Class: Community::AssistantUiElementsStreamingText::Component - BEM block `community-assistant_ui_elements_streaming_text`.
- `count:` (any) - required - How many words to show; clamped to the word count.
- `segments:` (any) - required - [{text:, mono:}], symbol or string keys.
- `streaming:` (boolean) - default false - Colours the last two words and shows the caret.
- PART `assistant-ui-elements-streaming-text` - The paragraph | states: data-status=running|complete (whether the run is streaming)
- PART `assistant-ui-elements-streaming-text-word` - One word, fading in
- PART `assistant-ui-elements-streaming-text-word-inner` - The word's text | states: data-fresh (one of the newest two words while streaming)
- PART `assistant-ui-elements-streaming-text-caret` - The pulsing caret while streaming
- WIRING root: `community--assistant-ui-elements-streaming-text` registers
