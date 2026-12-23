# community_assistant_ui_mcp_config - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_mcp_config (`assistant_ui_mcp_config`)

Class: Community::AssistantUiMcpConfig::Component - BEM block `community-assistant_ui_mcp_config`.
- `add_error:` (string) - Why the last add failed; the form opens with it.
- `add_url:` (string) - POSTed server[name], server[url], server[auth] and server[token] to add a custom server.
- `add_values:` (any) - What the add form shows again: {name:, url:, auth:}.
- `connect_url:` (string) - POSTed server_id to connect a server.
- `disconnect_url:` (string) - POSTed server_id to disconnect a server.
- `remove_url:` (string) - DELETEd server_id to remove a custom server.
- `servers:` (any) - default [] - The servers' state, connectors and custom servers (see AGENT_RULES).
- PART `assistant-ui-mcp-config` - The root around the trigger and the dialog
- PART `assistant-ui-mcp-config-trigger` - The MCP servers button
- PART `assistant-ui-mcp-config-server` - One server card | states: data-connection-state
- PART `assistant-ui-mcp-config-add` - The custom servers section, holding the add trigger and form
- PART `assistant-ui-mcp-config-add-form` - The new-server form | states: hidden while folded
- PART `assistant-ui-mcp-config-announcement` - A card's polite status region; data-status and data-error hold what a change announces
- WIRING root: `community--assistant-ui-mcp-config` registers
- WIRING card: `community--assistant-ui-mcp-config` targets card
- WIRING add_trigger: `community--assistant-ui-mcp-config` actions open on click; targets trigger
- WIRING add_form: `community--assistant-ui-mcp-config` actions authChanged on change, submitted on submit; targets form
- WIRING add_close: `community--assistant-ui-mcp-config` actions close on click
- RULE: servers: is an array of hashes {id:, name:, kind: "connector" | "custom", icon:, connection_state:, last_error:, authorization_url:}; connection_state is connected, connecting, auth_required, auth_pending, error or disconnected.
- RULE: Each action posts to its URL with server_id; leave a URL out and its button is not shown.
- RULE: To show the add form again with what was typed and why it failed, pass add_values: and add_error:.
