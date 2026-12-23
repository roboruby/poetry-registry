# community_assistant_ui_elements_todo_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_todo_list (`assistant_ui_elements_todo_list`)

Class: Community::AssistantUiElementsTodoList::Component - BEM block `community-assistant_ui_elements_todo_list`.
- `description:` (string) - default nil - A line under the heading.
- `id:` (string) - default nil - The root's DOM id.
- `items:` (any) - default [] - Rows {id:, text:, status:, description:, reason:}.
- `max_visible:` (any) - default nil - Rows shown before the fold.
- `revision:` (any) - default nil - A revision number shown after the count.
- `title:` (string) - default "Todos" - The heading.
- PART `assistant-ui-elements-todo-list` - The list root | states: data-expanded=true|false (when folding)
- PART `assistant-ui-elements-todo-list-count` - The done/total count
- PART `assistant-ui-elements-todo-list-list` - The rows
- PART `assistant-ui-elements-todo-list-item` - One row (data-status)
- PART `assistant-ui-elements-todo-list-marker` - The status marker
- PART `assistant-ui-elements-todo-list-text` - The row text
- PART `assistant-ui-elements-todo-list-detail` - A description or failure reason
- PART `assistant-ui-elements-todo-list-toggle` - The Show more / Show less button
- RULE: items: are hashes {id:, text:, status:, description:, reason:}; status is pending, active, done, failed or cancelled.
- RULE: max_visible: folds the rows past it (active and failed rows stay shown) behind a Show N more button the browser toggles.
- RULE: revision: appends " · rev N" to the count. Answer updates with a Turbo Stream replacing the root by id.
