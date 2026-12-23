# community_assistant_ui_elements_message_branches - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_message_branches (`assistant_ui_elements_message_branches`)

Class: Community::AssistantUiElementsMessageBranches::Component - BEM block `community-assistant_ui_elements_message_branches`.
- `index:` (integer) - default 0 - The response shown first; out of range shows the first.
- `variants:` (any) - default [] - The alternative responses, an array of strings.
- PART `assistant-ui-elements-message-branches` - The root; the controller's element
- PART `assistant-ui-elements-message-branches-variant` - One response; the others are hidden
- PART `assistant-ui-elements-message-branches-nav` - The previous button, counter and next button; drawn for two or more responses
- PART `assistant-ui-elements-message-branches-previous` - The previous button, disabled at the first response
- PART `assistant-ui-elements-message-branches-counter` - The "i / n" counter
- PART `assistant-ui-elements-message-branches-next` - The next button, disabled at the last response
- WIRING root: `community--assistant-ui-elements-message-branches` registers; values index
- WIRING variant: `community--assistant-ui-elements-message-branches` targets variant
- WIRING counter: `community--assistant-ui-elements-message-branches` targets counter
- WIRING previous: `community--assistant-ui-elements-message-branches` actions previous on click; targets previous
- WIRING next: `community--assistant-ui-elements-message-branches` actions next on click; targets next
- RULE: variants: is an array of strings, the alternative responses; index: picks the one shown first (out of range shows the first).
- RULE: Switching is browser state: the controller dispatches community--assistant-ui-elements-message-branches:change with {index}.
- RULE: The buttons stop at the ends (no wrap-around); the row is drawn only for two or more responses, and an empty variants: renders nothing.
