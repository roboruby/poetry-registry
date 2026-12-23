# community_assistant_ui_mermaid_diagram - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_mermaid_diagram (`assistant_ui_mermaid_diagram`)

Class: Community::AssistantUiMermaidDiagram::Component - BEM block `community-assistant_ui_mermaid_diagram`.
- `code:` (string) - default "" - The Mermaid source, without the ``` fence.
- `part:` (any) - The message part the fence sits in; its status decides whether the diagram is still streaming.
- PART `assistant-ui-mermaid-diagram` - The root (the base diagram's root keeps its assistant-ui-elements-mermaid-diagram names)
- RULE: code: is the Mermaid source of the fence, without the ``` lines.
- RULE: part: is the message part holding the fence; status "running" shows the skeleton, anything else (or no part) shows the diagram.
