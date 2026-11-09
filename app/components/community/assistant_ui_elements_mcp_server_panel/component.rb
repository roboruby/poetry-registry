# frozen_string_literal: true

module Community
  module AssistantUiElementsMcpServerPanel
    # A list of MCP servers with a "n of total connected" count, a status dot
    # per server and an optional single-open disclosure that shows a server's
    # transport, status and tool names. With toggleable: true the rows are
    # buttons and a small controller opens one server at a time at once; with
    # false only the server named by expanded_id: shows its panel. A server
    # that needs auth shows an Authorize button, a form posting server_id to
    # authorize_url:.
    #
    # Adapted from @assistant-ui/elements-mcp-server-panel (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Servers with the second one open
    #   <%= assistant_ui_elements_mcp_server_panel(servers: [{ id: "github", name: "GitHub", transport: "stdio", status: "connected", tools: ["create_pr"] }], expanded_id: "github", toggleable: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_mcp_server_panel

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      CONTROLLER = :"community--assistant-ui-elements-mcp-server-panel"
      STATUSES = %w[connected connecting needs-auth failed].freeze
      LABELS = { "connected" => "connected", "connecting" => "connecting", "needs-auth" => "needs auth", "failed" => "failed" }.freeze

      AGENT_RULES = [
        "servers: is [{id:, name:, transport:, status:, tools: []}]; status is connected, connecting, needs-auth or failed (anything else reads as failed).",
        "toggleable: true makes each row a button and opens one server at a time in the browser (event toggle {id, expanded}); false shows only expanded_id:'s panel.",
        "authorize_url: draws Authorize on a needs-auth server's open panel, posting server_id."
      ].freeze

      use_stimulus do
        on :root do
          controller(CONTROLLER, if: :toggleable) do
            register
            value :expanded_id, from: :expanded_value
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :servers, ActiveModel::Type::Value.new, default: [], doc: "Each { id:, name:, transport:, status:, tools: [] }."
      option :expanded_id, :string, doc: "The id of the server whose panel is open."
      option :toggleable, :boolean, default: false, doc: "true makes rows buttons that open one server at a time."
      option :authorize_url, :string, doc: "Where Authorize posts server_id; without it the button is dropped."

      part "assistant-ui-elements-mcp-server-panel", "The panel",
           states: {}
      part "assistant-ui-elements-mcp-server-panel-server", "One server",
           states: { "data-status" => { condition: "the server's status", values: STATUSES },
                     "data-expanded" => { condition: "whether its panel is open", values: %w[true false] } }

      def items
        @items ||= Array(servers).map do |server|
          h = server.to_h.transform_keys(&:to_sym)
          status = h[:status].to_s
          { id: h[:id].to_s, name: h[:name].to_s, transport: h[:transport].to_s,
            status: STATUSES.include?(status) ? status : "failed", tools: Array(h[:tools]).map(&:to_s) }
        end
      end

      def connected_count = items.count { _1[:status] == "connected" }
      def mono = SURFACES::MONO
      def label(item) = LABELS.fetch(item[:status])
      def expanded?(item) = expanded_id.to_s == item[:id]
      def panel_id(item) = "mcp_server_#{item[:id]}_panel"
      def show_panel?(item) = toggleable || expanded?(item)
      def authorize?(item) = item[:status] == "needs-auth" && authorize_url.present?
      def expanded_value = expanded_id.to_s

      def server_attributes(item)
        { "id" => "mcp_server_#{item[:id]}", "class" => css(:server), "data-slot" => "assistant-ui-elements-mcp-server-panel-server",
          "data-server-id" => item[:id], "data-status" => item[:status], "data-expanded" => expanded?(item).to_s }
      end

      def row_attributes(item)
        attrs = { "class" => class_names(css(:row), toggleable && css(:row_toggle)), "data-slot" => "assistant-ui-elements-mcp-server-panel-row" }
        return attrs unless toggleable

        attrs.merge("type" => "button", "aria-expanded" => expanded?(item).to_s, "aria-controls" => panel_id(item),
                    "data-action" => "click->#{CONTROLLER}#toggle")
      end
    end
  end
end
