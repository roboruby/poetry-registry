# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentCard
    # A card describing an agent: its name, version and provider, a
    # description, its skills, the endpoint and model it runs on, and a
    # Connect button (or a disabled Connected state). Connect posts to
    # connect_url, so the host's CSRF token rides along.
    #
    # Adapted from assistant-ui's elements-agent-card (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example An agent not yet connected
    #   <%= assistant_ui_elements_agent_card(name: "Research agent", description: "Finds sources.", provider: "Acme",
    #         version: "1.2.0", model: "gpt-5", endpoint: "https://agents.acme.dev/a2a",
    #         skills: [{ name: "search", description: "Search the web" }], connect_url: connect_agent_path(agent)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_agent_card

      AGENT_RULES = [
        "skills: is a list of { name:, description: }, string or symbol keys. connected: true shows the disabled Connected button.",
        "connect_url: is the route Connect posts to; without it Connect renders as a plain button with no form."
      ].freeze

      option :name, :string, required: true, doc: "The agent's name."
      option :description, :string, required: true, doc: "A sentence on what the agent does."
      option :provider, :string, required: true, doc: "Who runs the agent."
      option :version, :string, required: true, doc: "The agent's version, shown as v<version>."
      option :model, :string, required: true, doc: "The model the agent uses."
      option :endpoint, :string, required: true, doc: "The agent's endpoint, shown as text."
      option :skills, ActiveModel::Type::Value.new, default: [], doc: "List of { name:, description: }."
      option :connected, :boolean, default: false, doc: "Shows the disabled Connected button."
      option :connect_url, :string, doc: "The route the Connect button posts to."

      part "assistant-ui-elements-agent-card", "The card"
      part "assistant-ui-elements-agent-card-icon", "The bot icon tile"
      part "assistant-ui-elements-agent-card-skill", "One skill row: a name chip and its description"
      part "assistant-ui-elements-agent-card-connect", "The Connect or Connected button",
           states: { "data-connected" => { condition: "connected", values: %w[true] } }

      # @api private
      def skill_list
        Array(skills).map do |skill|
          h = skill.to_h.symbolize_keys
          [ h[:name].to_s, h[:description].to_s ]
        end
      end
    end
  end
end
