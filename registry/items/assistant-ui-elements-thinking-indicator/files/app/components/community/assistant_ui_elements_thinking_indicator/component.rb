# frozen_string_literal: true

module Community
  module AssistantUiElementsThinkingIndicator
    # A live status line that names what the agent is doing right now: a
    # pulsing dot, a shimmering label and, when given, the elapsed time. The
    # original re-mounts the label (key={label}) so its entrance replays when
    # the label changes: the host replaces the indicator by its id (Turbo
    # Stream) and the new element replays it.
    #
    # Adapted from @assistant-ui/elements-thinking-indicator (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_thinking_indicator(label: "Thinking", elapsed: "4s", id: "thinking_m1") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_thinking_indicator

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "elapsed: nil renders no time; an empty string still renders the (empty) span.",
        "To change the label, replace the whole indicator by its id so the entrance replays."
      ].freeze

      option :label, :string, doc: "What the agent is doing right now."
      option :elapsed, ActiveModel::Type::Value.new, default: nil, doc: "Elapsed time text (\"4s\"); nil hides it."
      option :id, :string, default: nil, doc: "DOM id of the root, for Turbo Stream replacement."

      part "assistant-ui-elements-thinking-indicator", "The status line"
      part "assistant-ui-elements-thinking-indicator-dot", "The pulsing dot"
      part "assistant-ui-elements-thinking-indicator-elapsed", "The elapsed time"

      def root_attributes
        own = super
        own["id"] = id if id.present?
        own
      end

      def elapsed? = !elapsed.nil?

      def mono = SURFACES::MONO
    end
  end
end
