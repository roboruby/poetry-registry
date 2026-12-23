# community_assistant_ui_elements_scroll_anchor - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_scroll_anchor (`assistant_ui_elements_scroll_anchor`)

Class: Community::AssistantUiElementsScrollAnchor::Component - BEM block `community-assistant_ui_elements_scroll_anchor`.
- `id:` (string) - default nil - The root's DOM id; rows take <id>_message_<index>.
- `messages:` (any) - default [] - The rows, each {role: "user" | "assistant", text:}.
- `paused:` (boolean) - default false - Holds the first three rows; nothing more arrives.
- PART `assistant-ui-elements-scroll-anchor` - The paper panel | states: data-paused=true|false (always); data-pinned=true|false (always)
- PART `assistant-ui-elements-scroll-anchor-viewport` - The column of rows (not reader-scrollable)
- PART `assistant-ui-elements-scroll-anchor-message` - One row | states: data-role=user|assistant (always); data-state=shown|pending (always)
- PART `assistant-ui-elements-scroll-anchor-fade` - The top fade
- PART `assistant-ui-elements-scroll-anchor-jump` - The new-messages pill, hidden while pinned
- PART `assistant-ui-elements-scroll-anchor-jump-count` - The pill's label
- WIRING root: `community--assistant-ui-elements-scroll-anchor` registers; values paused
- WIRING jump: `community--assistant-ui-elements-scroll-anchor` actions jump on click
- RULE: messages: are hashes {role: "user" | "assistant", text:}; with id: each row's DOM id is <id>_message_<index>.
- RULE: The server renders every row; the controller reveals rows past the first three in the browser and dispatches community--assistant-ui-elements-scroll-anchor:settled when all show and the view is pinned. paused: true holds the first three.
