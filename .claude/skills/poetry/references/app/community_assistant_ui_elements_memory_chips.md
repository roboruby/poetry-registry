# community_assistant_ui_elements_memory_chips - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_memory_chips (`assistant_ui_elements_memory_chips`)

Class: Community::AssistantUiElementsMemoryChips::Component - BEM block `community-assistant_ui_elements_memory_chips`.
- `chips:` (any) - default [] - Memories {id:, text:, change:}, in order.
- `forget_url:` (string) - default nil - URL each chip's forget button deletes to; absent means no button.
- PART `assistant-ui-elements-memory-chips` - The root
- PART `assistant-ui-elements-memory-chips-header` - The icon and count row
- PART `assistant-ui-elements-memory-chips-count` - The count text
- PART `assistant-ui-elements-memory-chips-list` - The chip row
- PART `assistant-ui-elements-memory-chips-chip` - One memory | states: data-change=added|updated|existing (the memory's change)
- PART `assistant-ui-elements-memory-chips-forget` - A chip's forget button
- RULE: chips: are hashes {id:, text:, change:}; change is the string added, updated or existing.
- RULE: The header counts chips whose change is not existing; with none it reads memory.
- RULE: forget_url: is optional; without it no forget button renders. Each button submits a DELETE with a hidden memory_id.
- RULE: Each chip's DOM id is memory_<id>.
