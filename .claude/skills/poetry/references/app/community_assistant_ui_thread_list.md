# community_assistant_ui_thread_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_thread_list (`assistant_ui_thread_list`)

Class: Community::AssistantUiThreadList::Component - BEM block `community-assistant_ui_thread_list`.
- `archive_url:` (string) - Where Archive posts, a template with :id.
- `current_id:` (any) - The id of the thread on screen; nil marks New Thread active.
- `delete_url:` (string) - Where Delete sends DELETE, a template with :id.
- `loading:` (boolean) - default false - Shows five skeleton rows in place of the threads.
- `new_url:` (string) - Where New Thread goes (a link).
- `rename_url:` (string) - Where Rename sends PATCH with the title param, a template with :id.
- `thread_url:` (string) - required - A thread's page, a template with :id.
- `threads:` (any) - default [] - The threads, {id:, title:, status:, updated_at:} hashes, in the host's order.
- `today:` (any) - The day the date groups count from; Date.current by default.
- PART `assistant-ui-thread-list` - The list root: New Thread, the search and the items
- PART `assistant-ui-thread-list-new` - The New Thread button | states: data-active (no thread is current)
- PART `assistant-ui-thread-list-search` - The search field and its icon
- PART `assistant-ui-thread-list-items` - The skeleton or the grouped threads
- PART `assistant-ui-thread-list-group` - One date group, hidden while search leaves it empty
- PART `assistant-ui-thread-list-group-label` - A group's heading: Today, Yesterday or Earlier
- PART `assistant-ui-thread-list-item` - One thread's row, DOM id thread_list_item_<id> | states: data-active (the current thread); data-renaming (the inline rename is open); data-status=running|regular (running while the thread's run goes on)
- PART `assistant-ui-thread-list-item-trigger` - The link to the thread
- PART `assistant-ui-thread-list-item-title` - The title, New Chat when it has none
- PART `assistant-ui-thread-list-item-rename` - The inline rename form
- PART `assistant-ui-thread-list-empty` - No threads found, shown when search matches nothing
- PART `assistant-ui-thread-list-skeleton` - The loading rows
- WIRING root: `community--assistant-ui-thread-list` registers
- WIRING search: `community--assistant-ui-thread-list` actions filter on input; targets search
- WIRING rename_input: `community--assistant-ui-thread-list` actions renameKeydown on keydown, renameBlur on blur
- RULE: threads: is an array of {id:, title:, status: "regular" | "archived", updated_at:} hashes; archived ones are not listed.
- RULE: thread_url:, rename_url:, archive_url: and delete_url: are templates with :id, such as "/threads/:id".
- RULE: Rename sends PATCH with title; Archive POST; Delete DELETE. Leave a URL out to drop its menu item.
