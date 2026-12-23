# community_assistant_ui_elements_message_actions - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_message_actions (`assistant_ui_elements_message_actions`)

Class: Community::AssistantUiElementsMessageActions::Component - BEM block `community-assistant_ui_elements_message_actions`.
- `copied:` (boolean) - default false - Renders the copied state (check icon, success colour).
- `message_id:` (string) - Sent as message_id with every form and in the more event's detail.
- `reaction:` (string) - one of up|down - The current reaction: "up", "down" or nil.
- `reaction_url:` (string) - Where helpful and unhelpful post reaction; without it both are disabled.
- `regenerate_url:` (string) - Where regenerate posts; without it the button is disabled.
- `regenerating:` (boolean) - default false - Spins the regenerate icon.
- `text:` (string) - required - The message text the copy button writes to the clipboard.
- PART `assistant-ui-elements-message-actions` - The row of controls | states: data-reaction=up|down| (always); data-regenerating=true|false (always); data-copied=true|false (always)
- PART `assistant-ui-elements-message-actions-copy` - The copy button
- PART `assistant-ui-elements-message-actions-copy-icon` - The copy glyph
- PART `assistant-ui-elements-message-actions-check-icon` - The check glyph shown once copied
- PART `assistant-ui-elements-message-actions-up` - The helpful button (aria-pressed)
- PART `assistant-ui-elements-message-actions-down` - The unhelpful button (aria-pressed)
- PART `assistant-ui-elements-message-actions-regenerate` - The regenerate button
- PART `assistant-ui-elements-message-actions-more` - The more button (dispatches more)
- WIRING root: `community--assistant-ui-elements-message-actions` registers; values text, message_id; actions submitted on submit, morphed on turbo:morph-element
- RULE: text: is what the copy button writes to the clipboard (browser only; copied: true renders the copied state).
- RULE: reaction_url: receives POST reaction="up" | "down" | "" ("" clears); regenerate_url: receives POST. Both carry message_id when given. Without a url the control renders disabled.
- RULE: reaction: ("up", "down" or nil) and regenerating: are the server's state; answer each POST with a Turbo Stream replacing the row. More dispatches community--assistant-ui-elements-message-actions:more { message_id }.
