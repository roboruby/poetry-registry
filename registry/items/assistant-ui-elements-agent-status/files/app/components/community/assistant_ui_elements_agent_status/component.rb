# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentStatus
    # One pill that always answers what the agent is doing and for how long:
    # a state icon (pulsing dot, ring, check or x), the label, an optional
    # elapsed time and a trailing control spot (pause while it runs, retry
    # once it ends). The host owns the state and sends a new pill through a
    # Turbo Stream; a new label fades and blurs in again.
    #
    # Adapted from assistant-ui's elements-agent-status (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_agent_status(state: "working", label: "Searching the docs", elapsed: "0:12") %>
    # @example A custom trailing control
    #   <%= assistant_ui_elements_agent_status(state: "done", label: "Finished") do |status| %>
    #     <% status.with_trailing { poetry_icon(name: :"external-link", class: "size-3") } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_agent_status

      STATES = %w[working waiting done failed].freeze
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "state: is a plain string: working, waiting, done or failed; it lands on data-state of the root.",
        "elapsed: is shown while working or waiting and hidden once done or failed.",
        "The trailing slot replaces the default pause (working, waiting) or rotate-ccw (done, failed) icon; the spot stays aria-hidden."
      ].freeze

      option :state, :string, default: "working", doc: "working, waiting, done or failed."
      option :label, :string, required: true, doc: "What the agent is doing."
      option :elapsed, :string, doc: "Elapsed time text, such as \"0:12\"; hidden when done or failed."

      renders_one :trailing, doc: "Replaces the default trailing icon; the spot keeps aria-hidden."

      part "assistant-ui-elements-agent-status", "The pill root",
           states: { "data-state" => { condition: "the agent's state", values: STATES } }
      part "assistant-ui-elements-agent-status-icon", "The state icon: pulsing dot, ring, check or x"
      part "assistant-ui-elements-agent-status-label", "The label; a new one fades and blurs in"
      part "assistant-ui-elements-agent-status-elapsed", "The elapsed time, while working or waiting"
      part "assistant-ui-elements-agent-status-trailing", "The trailing spot, aria-hidden"

      def root_attributes
        super({ "data-state" => state_name })
      end

      private

      def state_name = STATES.include?(state.to_s) ? state.to_s : "working"

      def ended? = %w[done failed].include?(state_name)

      def show_elapsed? = elapsed.present? && !ended?

      def trailing_icon = ended? ? :"rotate-ccw" : :pause

      def mono_class = SURFACES::MONO

      def dot_class
        class_names(css(:dot), state_name == "working" ? css(:dot_working) : css(:dot_waiting))
      end
    end
  end
end
