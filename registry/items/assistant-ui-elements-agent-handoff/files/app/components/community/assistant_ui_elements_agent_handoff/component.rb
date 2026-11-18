# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentHandoff
    # Control passing from one agent to another: a "from" pill, an arrow and a
    # "to" pill, the reason in muted text and, when there is any, a short
    # list of what was carried over. While the handoff is live the arrow and
    # the receiving pill wear the theme's chart-2 (the pill's words in its
    # text-safe neighbour, the info colour); once settled the sending
    # pill dims and both go neutral. Flip settled: by a Turbo morph and the
    # colours ease over 500 ms.
    #
    # Adapted from assistant-ui's elements-agent-handoff (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A live handoff
    #   <%= assistant_ui_elements_agent_handoff(from: "Planner", to: "Researcher", reason: "Needs web access.",
    #         carried: ["The brief"], settled: false) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_agent_handoff

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "from: and to: are the two agents' display names, reason: one sentence; carried: is an array of strings.",
        "Re-render the same element with settled: true when the receiving agent has taken over."
      ].freeze

      option :from, :string, required: true, doc: "The sending agent's name."
      option :to, :string, required: true, doc: "The receiving agent's name."
      option :reason, :string, required: true, doc: "Why control moved."
      option :carried, ActiveModel::Type::Value.new, default: [], doc: "Strings for what came along."
      option :settled, :boolean, default: false, doc: "True once the receiving agent has taken over."

      part "assistant-ui-elements-agent-handoff", "The column holding the pills, the reason and the carried list",
           states: { "data-settled" => "true or false" }
      part "assistant-ui-elements-agent-handoff-from", "The sending agent's pill"
      part "assistant-ui-elements-agent-handoff-arrow", "The arrow between the pills"
      part "assistant-ui-elements-agent-handoff-to", "The receiving agent's pill"
      part "assistant-ui-elements-agent-handoff-reason", "The reason"
      part "assistant-ui-elements-agent-handoff-carried", "The carried-over list"

      def root_attributes = super({ "data-settled" => settled.to_s })

      private

      def carried_items = Array(carried).map(&:to_s)

      def from_attributes
        element_attributes(:from, { "class" => class_names(SURFACES::FIELD, css(:from), ("opacity-45" if settled)),
                                    "data-slot" => "assistant-ui-elements-agent-handoff-from" })
      end

      def arrow_attributes
        { class: class_names(css(:arrow), settled ? "text-muted-foreground" : "text-chart-2"), "data-slot" => "assistant-ui-elements-agent-handoff-arrow",
          "aria-hidden" => "true" }
      end

      def to_attributes
        element_attributes(:to, { "class" => class_names(css(:to), settled ? "#{SURFACES::FIELD} text-foreground/80" : "bg-chart-2/12 text-info"),
                                  "data-slot" => "assistant-ui-elements-agent-handoff-to" })
      end
    end
  end
end
