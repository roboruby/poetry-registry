# community_assistant_ui_assistant_modal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_assistant_modal (`assistant_ui_assistant_modal`)

Class: Community::AssistantUiAssistantModal::Component - BEM block `community-assistant_ui_assistant_modal`.
Content block REQUIRED (the chat, such as the assistant-ui-thread block) - a blockless call raises.
- `archive_url:` (string) - The thread list's Archive target, a template with :id.
- `current_id:` (any) - The id of the thread on screen.
- `delete_url:` (string) - The thread list's Delete target, a template with :id.
- `new_url:` (string) - required - Where New Thread goes (a link).
- `open:` (boolean) - default false - Server-renders the window open.
- `rename_url:` (string) - The thread list's Rename target, a template with :id.
- `thread_url:` (string) - required - A thread's page, a template with :id.
- `threads:` (any) - default [] - The threads for the list, {id:, title:, status:, updated_at:} hashes.
- `title:` (string) - The current thread's title; New Chat when blank.
- PART `assistant-ui-assistant-modal` - The root, holding the controller
- PART `assistant-ui-assistant-modal-trigger` - The fixed corner box round the round button | states: data-popup-open (on its inner trigger while the window is open)
- PART `assistant-ui-assistant-modal-content` - The window's body inside the popover panel
- PART `assistant-ui-assistant-modal-resize-handle` - The corner handle that resizes the window
- PART `assistant-ui-assistant-modal-header` - The title row
- PART `assistant-ui-assistant-modal-title` - The heading: the thread's title, or Threads while the list shows
- PART `assistant-ui-assistant-modal-threads` - Around the Threads toggle (aria-pressed while the list shows)
- PART `assistant-ui-assistant-modal-new` - Around the New Thread link
- PART `assistant-ui-assistant-modal-thread` - The chat's wrapper, inert while the list shows
- PART `assistant-ui-assistant-modal-thread-list` - The thread list laid over the chat
- WIRING root: `community--assistant-ui-assistant-modal` registers
- RULE: The block is the chat itself, such as render "blocks/assistant_ui_thread"; the window gives it its whole body.
- RULE: threads: are assistant_ui_thread_list's {id:, title:, status:, updated_at:} hashes; thread_url:, rename_url:, archive_url: and delete_url: are its templates with :id and pass straight through.
- RULE: new_url: is a link; title: is the current thread's title (New Chat when blank).
