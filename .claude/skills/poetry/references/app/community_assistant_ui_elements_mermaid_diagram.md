# community_assistant_ui_elements_mermaid_diagram - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_mermaid_diagram (`assistant_ui_elements_mermaid_diagram`)

Class: Community::AssistantUiElementsMermaidDiagram::Component - BEM block `community-assistant_ui_elements_mermaid_diagram`.
- `code:` (string) - default "" - The Mermaid source, without the ``` fence.
- `library:` (string) - default "https://cdn.jsdelivr.net/npm/beautiful-mermaid@1.1.3/+esm" - Where beautiful-mermaid's ES module is imported from: a URL, or a bare specifier the host's importmap pins ("beautiful-mermaid").
- `streaming:` (boolean) - default false - Shows a skeleton instead of the diagram while the source is still arriving.
- PART `assistant-ui-elements-mermaid-diagram` - The root: a relative box holding the diagram and its maximize button; data-state is pending, rendered or error
- PART `assistant-ui-elements-mermaid-diagram-skeleton` - Three pulsing boxes joined by lines, shown while streaming and until the first draw
- PART `assistant-ui-elements-mermaid-diagram-fallback` - The source in a pre: shown when the diagram cannot be drawn, and without scripts
- PART `assistant-ui-elements-mermaid-diagram-diagram` - The drawn SVG, its styles scoped to this diagram
- PART `assistant-ui-elements-mermaid-diagram-trigger` - The maximize button, top right, shown on hover and focus
- PART `assistant-ui-elements-mermaid-diagram-overlay` - The full-screen modal dialog with its own background
- PART `assistant-ui-elements-mermaid-diagram-toolbar` - Zoom in, zoom out, reset and close, top right of the overlay
- WIRING root: `community--assistant-ui-elements-mermaid-diagram` registers; values code, streaming, library
- WIRING fallback: `community--assistant-ui-elements-mermaid-diagram` targets fallback
- WIRING message: `community--assistant-ui-elements-mermaid-diagram` targets message
- WIRING diagram: `community--assistant-ui-elements-mermaid-diagram` targets diagram
- WIRING trigger: `community--assistant-ui-elements-mermaid-diagram` actions open on click; targets trigger
- WIRING overlay: `community--assistant-ui-elements-mermaid-diagram` actions cancel on cancel; targets overlay
- WIRING viewport: `community--assistant-ui-elements-mermaid-diagram` targets viewport
- WIRING zoom_content: `community--assistant-ui-elements-mermaid-diagram` targets zoomContent
- WIRING zoom_in: `community--assistant-ui-elements-mermaid-diagram` actions zoomIn on click
- WIRING zoom_out: `community--assistant-ui-elements-mermaid-diagram` actions zoomOut on click
- WIRING reset: `community--assistant-ui-elements-mermaid-diagram` actions reset on click
- WIRING close: `community--assistant-ui-elements-mermaid-diagram` actions close on click; targets close
- RULE: code: is Mermaid source (flowchart, sequenceDiagram, stateDiagram-v2, classDiagram, erDiagram, ...), without the ``` fence.
- RULE: Pass streaming: true while the fenced block is still arriving; flip it to false (a Turbo morph or replace) once the block closes.
- RULE: library: is where beautiful-mermaid's ES module is imported from: jsDelivr by default, or a bare specifier the host's importmap pins.
