# community_assistant_ui_elements_prompt_library - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_prompt_library (`assistant_ui_elements_prompt_library`)

Class: Community::AssistantUiElementsPromptLibrary::Component - BEM block `community-assistant_ui_elements_prompt_library`.
- `insert_url:` (string) - default nil - Where an inserted prompt's id posts (prompt_id); absent posts nothing.
- `prompts:` (any) - default [] - The saved prompts: hashes {id:, name:, body:, variables: []}.
- `query:` (string) - default "" - The search text; rows whose name does not contain it start hidden.
- `selectable:` (boolean) - default true - Arrows and clicks move the selection in the browser.
- `selected_id:` (string) - default "" - The selected prompt's id at first render.
- PART `assistant-ui-elements-prompt-library` - The paper surface around the picker
- PART `assistant-ui-elements-prompt-library-search` - The search row: icon and field
- PART `assistant-ui-elements-prompt-library-input` - The combobox search field
- PART `assistant-ui-elements-prompt-library-list` - The listbox of prompts
- PART `assistant-ui-elements-prompt-library-option` - One prompt row (aria-selected when selected, hidden when filtered out)
- PART `assistant-ui-elements-prompt-library-name` - A row's prompt name
- PART `assistant-ui-elements-prompt-library-vars` - A row's variable count
- PART `assistant-ui-elements-prompt-library-empty` - The nothing-matches message
- PART `assistant-ui-elements-prompt-library-preview` - The selected prompt's preview
- PART `assistant-ui-elements-prompt-library-preview-item` - One prompt's body and chips inside the preview
- PART `assistant-ui-elements-prompt-library-variable` - A variable chip
- PART `assistant-ui-elements-prompt-library-form` - The hidden form an inserted prompt posts through
- WIRING root: `community--assistant-ui-elements-prompt-library` registers; values selected_id, selectable; actions filter on input, keydown on keydown, press on mousedown, pick on click, insertRow on dblclick, reapply on turbo:morph-element
- RULE: prompts: is a list of hashes {id:, name:, body:, variables: []} (string keys work).
- RULE: query: fills the search field; the server hides rows whose name does not contain it, the browser re-filters.
- RULE: selectable: true moves the selection locally (arrows, click) and dispatches :select with {id}.
- RULE: insert_url: absent posts nothing; present, Enter, a double-click (or a click when not selectable) POSTs prompt_id to it.
