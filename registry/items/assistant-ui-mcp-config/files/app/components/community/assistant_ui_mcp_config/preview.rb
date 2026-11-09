# frozen_string_literal: true

module Community
  module AssistantUiMcpConfig
    class Preview < Poetry::Core::Preview::Base
      SERVERS = [
        { id: "github", name: "GitHub", kind: "connector", connection_state: "connected" },
        { id: "linear", name: "Linear", kind: "connector", connection_state: "auth_required", authorization_url: "https://linear.app/oauth/authorize" },
        { id: "docs", name: "Internal docs", kind: "custom", connection_state: "error", last_error: { message: "401 Unauthorized: the bearer token was rejected." } }
      ].freeze

      def default
        render_component(servers: SERVERS, connect_url: "/mcp/connections", disconnect_url: "/mcp/disconnections",
                         remove_url: "/mcp/servers", add_url: "/mcp/servers")
      end
    end
  end
end
