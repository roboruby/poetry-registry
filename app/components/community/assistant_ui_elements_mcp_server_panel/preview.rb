# frozen_string_literal: true

module Community
  module AssistantUiElementsMcpServerPanel
    class Preview < Poetry::Core::Preview::Base
      SERVERS = [
        { id: "github", name: "GitHub", transport: "stdio", status: "connected", tools: %w[search_issues create_pr list_repos] },
        { id: "linear", name: "Linear", transport: "sse", status: "needs-auth", tools: %w[create_issue update_issue] },
        { id: "figma", name: "Figma", transport: "http", status: "failed", tools: [] }
      ].freeze

      def toggleable
        render_component(servers: SERVERS, expanded_id: "linear", toggleable: true, authorize_url: "/mcp/authorize")
      end

      def static
        render_component(servers: SERVERS, expanded_id: "github")
      end
    end
  end
end
