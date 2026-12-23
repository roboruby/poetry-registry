# community_assistant_ui_elements_diagram - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_diagram (`assistant_ui_elements_diagram`)

Class: Community::AssistantUiElementsDiagram::Component - BEM block `community-assistant_ui_elements_diagram`.
- `expand_url:` (string) - Where the full-screen control goes; without it the control is disabled.
- `title:` (string) - required - The name shown in the header; long ones truncate.
- `zoom:` (float) - default 1.0 - The starting scale, 1 being 100%.
- PART `assistant-ui-elements-diagram` - The root
- PART `assistant-ui-elements-diagram-title` - The title
- PART `assistant-ui-elements-diagram-zoom` - The zoom percentage
- PART `assistant-ui-elements-diagram-zoom-out` - The zoom out button
- PART `assistant-ui-elements-diagram-zoom-in` - The zoom in button
- PART `assistant-ui-elements-diagram-reset` - The reset button
- PART `assistant-ui-elements-diagram-expand` - The full-screen link or disabled button
- PART `assistant-ui-elements-diagram-viewport` - The clipping viewport
- PART `assistant-ui-elements-diagram-canvas` - The scaled canvas holding the diagram
- WIRING root: `community--assistant-ui-elements-diagram` registers; values zoom
- WIRING canvas: `community--assistant-ui-elements-diagram` targets canvas
- WIRING zoom_label: `community--assistant-ui-elements-diagram` targets label
- WIRING zoom_out: `community--assistant-ui-elements-diagram` actions zoomOut on click
- WIRING zoom_in: `community--assistant-ui-elements-diagram` actions zoomIn on click
- WIRING reset: `community--assistant-ui-elements-diagram` actions reset on click
- RULE: The block is the diagram. zoom: is the starting scale; the zoom buttons change it in the browser, reset returns to it.
- RULE: expand_url: makes the maximize control a link; without it the control is disabled. A URL that is not http, https, mailto or relative is dropped.
