# community_assistant_ui_elements_thread_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_thread_list (`assistant_ui_elements_thread_list`)

Class: Community::AssistantUiElementsThreadList::Component - BEM block `community-assistant_ui_elements_thread_list`.
- `active_index:` (integer) - default 0 - The index of the highlighted row.
- `delete_url:` (string) - Where the delete button sends thread_id and index (DELETE).
- `rename_url:` (string) - Where the rename button sends thread_id and index (GET).
- `select_url:` (string) - Where selecting a row posts thread_id and index.
- `threads:` (any) - required - [{id:, title:, time:, unread:}].
- PART `assistant-ui-elements-thread-list` - The list
- PART `assistant-ui-elements-thread-list-heading` - The Today heading
- PART `assistant-ui-elements-thread-list-row` - One thread's row | states: data-active=true|false (always)
- PART `assistant-ui-elements-thread-list-select` - The row's content (a button when select_url: is given)
- PART `assistant-ui-elements-thread-list-title` - The thread title
- PART `assistant-ui-elements-thread-list-meta` - The time and unread dot
- PART `assistant-ui-elements-thread-list-unread` - The unread dot
- PART `assistant-ui-elements-thread-list-actions` - The rename and delete buttons
- PART `assistant-ui-elements-thread-list-rename` - The rename button
- PART `assistant-ui-elements-thread-list-delete` - The delete button
- WIRING root: `community--assistant-ui-elements-thread-list` registers; actions submitted on submit, finished on turbo:submit-end, morphed on turbo:morph-element
- RULE: threads: is [{id:, title:, time:, unread:}]; active_index: is the highlighted row's index (default 0).
- RULE: select_url: receives POST thread_id and index; rename_url: receives GET thread_id and index; delete_url: receives DELETE thread_id and index. An absent url leaves its control out.
- RULE: Answer a select with a Turbo Stream replacing the list by its id: with the new active_index.
