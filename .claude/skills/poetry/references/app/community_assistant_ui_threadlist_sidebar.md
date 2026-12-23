# community_assistant_ui_threadlist_sidebar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_threadlist_sidebar (`assistant_ui_threadlist_sidebar`)

Class: Community::AssistantUiThreadlistSidebar::Component - BEM block `community-assistant_ui_threadlist_sidebar`.
- `archive_url:` (string) - Where Archive posts, a template with :id.
- `collapsible:` (symbol) - default "offcanvas" - Poetry's sidebar collapse mode: offcanvas, icon or none (none drops the rail).
- `current_id:` (any) - The id of the thread on screen.
- `delete_url:` (string) - Where Delete sends DELETE, a template with :id.
- `home_url:` (string) - default "https://assistant-ui.com" - The header link (opens in a new tab); nil drops it.
- `loading:` (boolean) - default false - Shows the thread list's skeleton.
- `new_url:` (string) - Where New Thread goes.
- `open:` (boolean) - default true - Expanded at first paint; feed it from the sidebar_state cookie.
- `rename_url:` (string) - Where Rename sends PATCH, a template with :id.
- `side:` (symbol) - default "left" - Which edge the column hangs on: left or right.
- `source_url:` (string) - default "https://github.com/assistant-ui/assistant-ui" - The footer View Source link (opens in a new tab); nil drops it.
- `thread_url:` (string) - required - A thread's page, a template with :id.
- `threads:` (any) - default [] - The thread list's threads, {id:, title:, status:, updated_at:} hashes.
- `title:` (string) - default "assistant-ui" - The header link's name.
- `today:` (any) - The day the thread list's date groups count from.
- `variant:` (symbol) - default "sidebar" - The column treatment: sidebar, floating or inset.
- PART `assistant-ui-threadlist-sidebar` - The shell root around Poetry's sidebar wrapper
- PART `assistant-ui-threadlist-sidebar-header-link` - The header's brand link (a large sidebar menu button)
- PART `assistant-ui-threadlist-sidebar-content` - The scrolling middle holding the thread list
- PART `assistant-ui-threadlist-sidebar-footer-link` - The footer's View Source link (a large sidebar menu button)
- RULE: The block is the page beside the column (the sidebar's inset): put poetry_sidebar_trigger in it.
- RULE: threads:, current_id: and the *_url: templates are the assistant-ui-thread-list options, passed through.
- RULE: home_url: and source_url: are the header and footer links; nil drops that link.
