# community_cult_ui_prompt_library - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_prompt_library (`cult_ui_prompt_library`)

Class: Community::CultUiPromptLibrary::Component - BEM block `community-cult_ui_prompt_library`.
- `copy:` (boolean) - default true - Whether choosing a row copies its prompt to the clipboard.
- `create_label:` (string) - default "dynamic" - The footer row that opens the dialog.
- `dialog_description:` (string) - default "dynamic" - The dialog's description.
- `dialog_title:` (string) - default "dynamic" - The dialog's title.
- `empty_text:` (string) - default "dynamic" - What the list says when nothing matches.
- `label:` (string) - default "dynamic" - The trigger's label.
- `prompts:` (any) - default [] - The prompts: hashes {id:, title:, description:, prompt:, category:, custom:}.
- `search_placeholder:` (string) - default "dynamic" - The search box's placeholder.
- PART `cult-ui-prompt-library` - The root around the trigger, the popover and the dialog
- PART `cult-ui-prompt-library-footer` - The row under the list that opens the dialog
- PART `cult-ui-prompt-library-form` - The dialog's form
- WIRING root: `community--cult-ui-prompt-library` registers; values copy; actions select on poetry:command:select, highlight on poetry:command:highlight, opened on poetry:popover:open, closed on poetry:popover:closed
- RULE: prompts: is a list of hashes {id:, title:, description:, prompt:, category:, custom:} (string keys work); rows sit in groups by category in the order first given, and custom: true rows sit in the Custom group.
- RULE: Choosing a row copies its prompt (copy: false turns that off) and dispatches community--cult-ui-prompt-library:select with detail {id, title, prompt, category}; a prompt made in the dialog dispatches :create with detail.prompt and lives in the page only: persist it from that event.
