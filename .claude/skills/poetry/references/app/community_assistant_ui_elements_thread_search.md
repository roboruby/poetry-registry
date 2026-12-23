# community_assistant_ui_elements_thread_search - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_thread_search (`assistant_ui_elements_thread_search`)

Class: Community::AssistantUiElementsThreadSearch::Component - BEM block `community-assistant_ui_elements_thread_search`.
- `active_id:` (string) - The active (highlighted) thread's id.
- `query:` (string) - default "" - The search text the field opens with; the list renders filtered by it.
- `select_url:` (string) - Where a picked thread's id posts as thread_id; nothing posts without it.
- `threads:` (any) - default [] - The threads: [{id:, title:, group:, preview:, pinned:}].
- PART `assistant-ui-elements-thread-search` - The paper surface around the search
- PART `assistant-ui-elements-thread-search-field` - The search field row
- PART `assistant-ui-elements-thread-search-input` - The combobox input
- PART `assistant-ui-elements-thread-search-list` - The listbox of groups
- PART `assistant-ui-elements-thread-search-group` - One group of rows (data-group)
- PART `assistant-ui-elements-thread-search-group-label` - A group's label
- PART `assistant-ui-elements-thread-search-option` - One thread row (data-thread-id; aria-selected marks the active row)
- PART `assistant-ui-elements-thread-search-title` - A row's title
- PART `assistant-ui-elements-thread-search-preview` - A row's preview line
- PART `assistant-ui-elements-thread-search-pin` - The pin icon on a pinned row
- PART `assistant-ui-elements-thread-search-empty` - The no-match status
- PART `assistant-ui-elements-thread-search-query` - The query echoed in the no-match status
- PART `assistant-ui-elements-thread-search-form` - The hidden form a picked thread posts through (select_url:)
- WIRING root: `community--assistant-ui-elements-thread-search` registers; actions filter on input, key on keydown, hold on mousedown, pick on click, resync on turbo:morph-element
- WIRING form: `community--assistant-ui-elements-thread-search` targets form
- WIRING input: `community--assistant-ui-elements-thread-search` targets input
- RULE: threads: is [{id:, title:, group:, preview:, pinned:}] (string keys work); pinned threads show first, then each group in the order its first match appears.
- RULE: query: and active_id: are the starting state; the browser filters and moves the active row itself and dispatches query-change {query} and active-change {id}.
- RULE: Pass select_url: and a click on a row or Enter on the active match posts thread_id to it; without it nothing posts.
