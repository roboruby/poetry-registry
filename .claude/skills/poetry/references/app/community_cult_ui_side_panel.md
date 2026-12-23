# community_cult_ui_side_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_side_panel (`cult_ui_side_panel`)

Class: Community::CultUiSidePanel::Component - BEM block `community-cult_ui_side_panel`.
- `open:` (boolean) - default false - Renders the panel open.
Slots: header (The top row, always shown: a title and the button that moves the panel.).
- PART `cult-ui-side-panel` - The root, the width of its container | states: data-open=true|false (always - open:, then the controller)
- PART `cult-ui-side-panel-panel` - The dark panel: its width and curve
- PART `cult-ui-side-panel-header` - The top row, always shown
- PART `cult-ui-side-panel-content` - The row that grows to the content's height
- PART `cult-ui-side-panel-body` - The clipped content, hidden and inert while closed
- PART `cult-ui-side-panel-inner` - The content, which fades and rises in after the width is done
- WIRING root: `community--cult-ui-side-panel` registers; values open; actions command on command, morphed on turbo:morph-element
- WIRING content: `community--cult-ui-side-panel` targets content
- WIRING body: `community--cult-ui-side-panel` targets body
- RULE: Give it an id: and a button with commandfor: that id and command: "--toggle" (also "--open", "--close") moves it; the controller keeps aria-expanded and aria-controls on those buttons.
- RULE: with_header is the top row, always shown. The block is the content, shown only while open.
