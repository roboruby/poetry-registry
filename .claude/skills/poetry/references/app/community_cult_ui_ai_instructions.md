# community_cult_ui_ai_instructions - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_ai_instructions (`cult_ui_ai_instructions`)

Class: Community::CultUiAiInstructions::Component - BEM block `community-cult_ui_ai_instructions`.
- `create_label:` (string) - default "New Instruction" - The footer row that opens the dialog.
- `dialog_description:` (string) - default "Create a custom instruction to guide the AI's behavior." - The dialog's description.
- `dialog_title:` (string) - default "Create Instruction" - The dialog's title.
- `empty_text:` (string) - default "No instructions found." - What the list says when nothing matches.
- `heading:` (string) - default "Available Instructions" - The list's heading.
- `instructions:` (any) - default [] - The instructions: hashes {id:, title:, description:, content:, custom:}.
- `label:` (string) - default "Instructions" - The trigger's label.
- `name:` (string) - When given, hidden inputs name[] carry the active ids in a host form.
- `placeholder:` (string) - default "Search instructions..." - The search box's placeholder.
- `value:` (any) - default [] - The ids of the active instructions.
- PART `cult-ui-ai-instructions` - The root around the trigger, the popover, the dialog and the hidden inputs
- PART `cult-ui-ai-instructions-count` - The trigger's count of active instructions, hidden at zero
- PART `cult-ui-ai-instructions-checkbox` - The row's square, filled and checked while active
- PART `cult-ui-ai-instructions-footer` - The row under the list that opens the dialog
- PART `cult-ui-ai-instructions-form` - The dialog's form
- WIRING root: `community--cult-ui-ai-instructions` registers; values value, name; actions select on poetry:command:select, highlight on poetry:command:highlight, opened on poetry:popover:open, closed on poetry:popover:closed
- RULE: instructions: is a list of hashes {id:, title:, description:, content:, custom:} (string keys work); content: is the full text the hover preview shows, and a row without it has no preview.
- RULE: value: lists the active ids. Listen for community--cult-ui-ai-instructions:change (detail.value, the ids) and :create (detail.instruction); or pass name: and hidden inputs name[] carry the ids in a host form.
- RULE: Instructions made in the dialog live in the page only: persist them from the create event.
