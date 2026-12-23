# community_assistant_ui_assistant_sidebar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_assistant_sidebar (`assistant_ui_assistant_sidebar`)

Class: Community::AssistantUiAssistantSidebar::Component - BEM block `community-assistant_ui_assistant_sidebar`.
Slots: thread (The assistant thread, drawn in the right panel.).
- PART `assistant-ui-assistant-sidebar` - The root, filling its parent's height
- RULE: The block is the host's page (left panel); the thread goes in with_thread (right panel), usually the assistant-ui-thread block.
- RULE: Give the root a height (h-screen, h-[560px]); both panels fill it and scroll their own content.
