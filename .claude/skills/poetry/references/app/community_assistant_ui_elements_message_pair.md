# community_assistant_ui_elements_message_pair - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_message_pair (`assistant_ui_elements_message_pair`)

Class: Community::AssistantUiElementsMessagePair::Component - BEM block `community-assistant_ui_elements_message_pair`.
- `copy:` (boolean) - default false - Shows the copy button, which copies the shown words.
- `id:` (string) - The message's id; the root's DOM id is message_<id>.
- `regenerate_url:` (string) - Where the regenerate button posts; without it the button is not rendered.
- `streaming:` (boolean) - default false - Colours the newest two words and shows the caret; data-status running.
- `user_message:` (string) - required - The user's line.
- `variant:` (string) - default "bubble" - "bubble" (a paper bubble) or "flat" (plain text at the end).
- `visible_words:` (integer) - required - How many words are shown; clamped to the word count.
- `words:` (any) - required - The reply's words, an array of strings.
- PART `assistant-ui-elements-message-pair` - The pair's column | states: data-status=running|complete (whether the reply is streaming)
- PART `assistant-ui-elements-message-pair-user` - The user's line | states: data-variant=bubble|flat (always)
- PART `assistant-ui-elements-message-pair-assistant` - The reply and its actions; it takes focus from script (tabindex -1)
- PART `assistant-ui-elements-message-pair-actions` - The hover-revealed actions row
- PART `assistant-ui-elements-message-pair-copy` - The copy button
- PART `assistant-ui-elements-message-pair-regenerate` - The regenerate button
- WIRING root: `community--assistant-ui-elements-message-pair` (if actions?) registers
- WIRING copy: `community--assistant-ui-elements-message-pair` (if copy) actions copy on click
- WIRING regenerate: `community--assistant-ui-elements-message-pair` (if actions?) actions hold on click
- RULE: words: is the reply's word list; visible_words: how many are shown. Raise visible_words and replace the pair by Turbo Stream (DOM id message_<id>) to stream; streaming: true colours the newest two and shows the caret.
- RULE: copy: true copies the shown words in the browser; regenerate_url: is where the regenerate button posts.
- RULE: Neither button is drawn while streaming: is true; render the finished pair with streaming: false to bring them back.
