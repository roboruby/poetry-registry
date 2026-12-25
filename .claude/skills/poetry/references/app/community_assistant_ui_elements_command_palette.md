# community_assistant_ui_elements_command_palette - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_command_palette (`assistant_ui_elements_command_palette`)

Class: Community::AssistantUiElementsCommandPalette::Component - BEM block `community-assistant_ui_elements_command_palette`.
- `active_id:` (string) - The highlighted command's id (the first visible one when absent).
- `commands:` (any) - default [] - The commands: hashes {id:, label:, group:, keys: []}.
- `query:` (string) - default "" - The query the input opens with; the list renders filtered by it.
- `run_url:` (string) - Where a picked command's id posts; nothing posts without it.
- PART `assistant-ui-elements-command-palette` - The floating surface around the palette
- PART `assistant-ui-elements-command-palette-esc` - The esc hint at the end of the input row
- PART `assistant-ui-elements-command-palette-keys` - A row's shortcut key chips
- PART `assistant-ui-elements-command-palette-form` - The hidden form a picked command posts through (run_url:)
- WIRING root: `community--assistant-ui-elements-command-palette` registers; actions run on poetry:command:select, filter on poetry:command:filter
- WIRING form: `community--assistant-ui-elements-command-palette` targets form
- WIRING query: `community--assistant-ui-elements-command-palette` targets query
- RULE: commands: is a list of hashes {id:, label:, group:, keys: []} (string keys work); groups show in first-appearance order.
- RULE: Pass run_url: and picking a command (Enter or a click) posts id=<command id> to it; without run_url: nothing posts.
- RULE: query: fills the input and the server renders the filtered list; active_id: seats the highlight, which only the arrow keys move (typing keeps it on its row, a hovered row is only tinted).
