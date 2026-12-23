# community_assistant_ui_elements_canvas_split - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_canvas_split (`assistant_ui_elements_canvas_split`)

Class: Community::AssistantUiElementsCanvasSplit::Component - BEM block `community-assistant_ui_elements_canvas_split`.
- `close_url:` (string) - Where the close control links; without it the control is disabled.
- `copy:` (boolean) - default true - false disables the copy button.
- `saved:` (boolean) - default false - true shows "saved" with a check; false shows "editing".
- `title:` (string) - required - The document's title, in the header and the copy button's name.
- `version:` (integer) - default 1 - The document's version, shown as v<version>.
- `writing:` (boolean) - default false - Shows the pulsing caret after the last line; the root's data-status is running.
Slots: messages (One thread message: speaker: "user" or "assistant", id: and class: optional; the block is its text.; many; with_message yields NOTHING to the block - no |param|, write content directly), lines (One document line: heading: true for the title line, id: and class: optional; the block is its text.; many; with_line yields NOTHING to the block - no |param|, write content directly).
- PART `assistant-ui-elements-canvas-split` - The paper panel, an @container | states: data-status=running|complete (always)
- PART `assistant-ui-elements-canvas-split-thread` - The thread column (a row above the document under @xl)
- PART `assistant-ui-elements-canvas-split-message` - One message | states: data-speaker=user|assistant (always)
- PART `assistant-ui-elements-canvas-split-document` - The document column
- PART `assistant-ui-elements-canvas-split-header` - The document's header bar
- PART `assistant-ui-elements-canvas-split-copy` - The copy button
- PART `assistant-ui-elements-canvas-split-close` - The close control: a link to close_url:, or a disabled button
- PART `assistant-ui-elements-canvas-split-body` - The document body, scrolling at @xl
- PART `assistant-ui-elements-canvas-split-line` - One document line | states: data-heading (the line is a heading)
- PART `assistant-ui-elements-canvas-split-caret` - The writing caret
- WIRING root: `community--assistant-ui-elements-canvas-split` (if copy) registers
- WIRING body: `community--assistant-ui-elements-canvas-split` (if copy) targets body
- WIRING copy: `community--assistant-ui-elements-canvas-split` (if copy) actions copy on click
- RULE: with_message(speaker: "user" | "assistant") { text } fills the thread column; with_line(heading: false) { text } fills the document body, in order. Pass id: to either for a stable DOM id a Turbo Stream can target.
- RULE: The server sets writing: (the caret, data-status running) and saved: (saved or editing); replace the canvas or append lines by Turbo Stream as the document is written.
- RULE: close_url: is where the close control links; leave it out and the control is disabled. copy: false disables copy.
