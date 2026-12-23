# community_assistant_ui_elements_mcp_server_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_mcp_server_panel (`assistant_ui_elements_mcp_server_panel`)

Class: Community::AssistantUiElementsMcpServerPanel::Component - BEM block `community-assistant_ui_elements_mcp_server_panel`.
- `authorize_url:` (string) - Where Authorize posts server_id; without it the button is dropped.
- `expanded_id:` (string) - The id of the server whose panel is open.
- `servers:` (any) - default [] - Each { id:, name:, transport:, status:, tools: [] }.
- `toggleable:` (boolean) - default false - true makes rows buttons that open one server at a time.
- PART `assistant-ui-elements-mcp-server-panel` - The panel
- PART `assistant-ui-elements-mcp-server-panel-server` - One server | states: data-status=connected|connecting|needs-auth|failed (the server's status); data-expanded=true|false (whether its panel is open)
- WIRING root: `community--assistant-ui-elements-mcp-server-panel` (if toggleable) registers; values expanded_id; actions morphed on turbo:morph-element
- RULE: servers: is [{id:, name:, transport:, status:, tools: []}]; status is connected, connecting, needs-auth or failed (anything else reads as failed).
- RULE: toggleable: true makes each row a button and opens one server at a time in the browser (event toggle {id, expanded}); false shows only expanded_id:'s panel.
- RULE: authorize_url: draws Authorize on a needs-auth server's open panel, posting server_id.
