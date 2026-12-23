# community_assistant_ui_elements_computer_use - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_computer_use (`assistant_ui_elements_computer_use`)

Class: Community::AssistantUiElementsComputerUse::Component - BEM block `community-assistant_ui_elements_computer_use`.
- `active_index:` (integer) - default 0 - The step the cursor is on; clamped to the steps.
- `steps:` (any) - default "dynamic" - The agent's steps: {id:, action:, target:, x:, y:}, x and y in percent.
- `url:` (string) - required - The address shown in the window bar.
- PART `assistant-ui-elements-computer-use` - The window
- PART `assistant-ui-elements-computer-use-bar` - The window bar
- PART `assistant-ui-elements-computer-use-url` - The address pill
- PART `assistant-ui-elements-computer-use-screen` - The screen area holding the block, the trail and the cursor
- PART `assistant-ui-elements-computer-use-trail` - One trail dot
- PART `assistant-ui-elements-computer-use-cursor` - The cursor at the active step
- PART `assistant-ui-elements-computer-use-footer` - The footer for the active step
- PART `assistant-ui-elements-computer-use-count` - The step count
- RULE: steps: is an array of {id:, action:, target:, x:, y:} with x and y as percentages of the screen; the block is the screen.
- RULE: The server sets active_index:; morph the component to move the cursor. An out of range index is clamped.
