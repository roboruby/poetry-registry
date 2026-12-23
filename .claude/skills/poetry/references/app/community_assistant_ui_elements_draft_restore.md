# community_assistant_ui_elements_draft_restore - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_draft_restore (`assistant_ui_elements_draft_restore`)

Class: Community::AssistantUiElementsDraftRestore::Component - BEM block `community-assistant_ui_elements_draft_restore`.
- `discard_url:` (string) - The URL the discard form sends DELETE to; without it the button is disabled.
- `draft:` (string) - required - The unsent draft text.
- `restore_url:` (string) - The URL the Restore form posts to; without it the button is disabled.
- `saved_at:` (string) - required - When it was saved, as shown (e.g. '2 min ago').
- PART `assistant-ui-elements-draft-restore` - The card root
- PART `assistant-ui-elements-draft-restore-icon` - The pencil icon
- PART `assistant-ui-elements-draft-restore-text` - The truncated draft
- PART `assistant-ui-elements-draft-restore-meta` - The unsent draft caption
- PART `assistant-ui-elements-draft-restore-restore` - The Restore button
- PART `assistant-ui-elements-draft-restore-discard` - The discard button
- RULE: Restore is a form_with POST to restore_url:; discard is a form_with DELETE to discard_url:. With no url the control renders disabled.
- RULE: draft: is the unsent text, truncated to one line; saved_at: is a human string such as '2 min ago'.
