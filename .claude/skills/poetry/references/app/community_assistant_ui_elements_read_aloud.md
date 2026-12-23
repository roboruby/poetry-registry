# community_assistant_ui_elements_read_aloud - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_read_aloud (`assistant_ui_elements_read_aloud`)

Class: Community::AssistantUiElementsReadAloud::Component - BEM block `community-assistant_ui_elements_read_aloud`.
- `duration:` (string) - default "0:00" - Total time label.
- `elapsed:` (string) - default "0:00" - Elapsed time label.
- `id:` (string) - default nil - DOM id the host re-renders the card by.
- `playing:` (boolean) - default false - Whether speech is playing.
- `rate:` (any) - default 1 - Playback speed, shown as e.g. 1.25×.
- `rate_url:` (string) - default nil - POST target for the speed button; absent renders a plain button.
- `spoken_index:` (integer) - default 0 - The current word's position; earlier words are spoken.
- `toggle_url:` (string) - default nil - POST target for play/pause (playing=true|false); absent renders a plain button.
- `words:` (any) - default [] - The words, in order.
- PART `assistant-ui-elements-read-aloud` - The root, data-playing true or false
- PART `assistant-ui-elements-read-aloud-words` - The paragraph
- PART `assistant-ui-elements-read-aloud-word` - One word, data-state spoken, current or upcoming
- PART `assistant-ui-elements-read-aloud-controls` - The controls row
- PART `assistant-ui-elements-read-aloud-toggle` - The play/pause button
- PART `assistant-ui-elements-read-aloud-play-icon` - The play icon
- PART `assistant-ui-elements-read-aloud-pause-icon` - The pause icon
- PART `assistant-ui-elements-read-aloud-progress` - The progress bar
- PART `assistant-ui-elements-read-aloud-progress-fill` - The progress fill
- PART `assistant-ui-elements-read-aloud-time` - The elapsed / total label
- PART `assistant-ui-elements-read-aloud-rate` - The speed button
- PART `assistant-ui-elements-read-aloud-volume` - The volume icon
- WIRING root: `community--assistant-ui-elements-read-aloud` registers
- RULE: words: is an array of strings; spoken_index: is the current word (words before it are spoken, past the end means all spoken).
- RULE: toggle_url:/rate_url: absent render the same buttons with no form. Re-render the card by id: as speech advances.
