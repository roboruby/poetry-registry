# community_assistant_ui_elements_edit_message - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_edit_message (`assistant_ui_elements_edit_message`)

Class: Community::AssistantUiElementsEditMessage::Component - BEM block `community-assistant_ui_elements_edit_message`.
- `discarded_replies:` (integer) - default 0 - How many replies after it sending would discard.
- `editing:` (boolean) - default false - Show the editor first (the browser toggles it after load).
- `url:` (string) - Where Send PATCHes the text; without it Send is disabled.
- `value:` (string) - default "" - The sent message's text.
- `warning:` (string) - The warning's words, in place of "sending discards N replies"; shown when discarded_replies is above 0.
- PART `assistant-ui-elements-edit-message` - The root | states: data-editing=true|false (which half is shown)
- PART `assistant-ui-elements-edit-message-bubble` - The message as sent, a button that starts editing
- PART `assistant-ui-elements-edit-message-editor` - The editor surface
- PART `assistant-ui-elements-edit-message-input` - The textarea (name text)
- PART `assistant-ui-elements-edit-message-warning` - The discarded-replies warning
- PART `assistant-ui-elements-edit-message-cancel` - The Cancel button
- PART `assistant-ui-elements-edit-message-send` - The Send button
- WIRING root: `community--assistant-ui-elements-edit-message` registers; actions morphed on turbo:morph-element
- RULE: value: is the message text; editing: true shows the editor first, false the bubble. The browser swaps them after load.
- RULE: url: is where Send PATCHes text; without it Send is disabled.
- RULE: discarded_replies: > 0 shows the 'sending discards N replies' warning; warning: replaces those words when the host does something else with the replies (for one that branches: 'sending starts a new branch; 2 replies stay on the old one').
