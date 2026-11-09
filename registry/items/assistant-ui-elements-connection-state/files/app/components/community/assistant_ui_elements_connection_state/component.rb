# frozen_string_literal: true

module Community
  module AssistantUiElementsConnectionState
    # A small pill that tells the reader what happened to the stream: the
    # connection dropped (the run kept going on the server) with a Reconnect
    # button, a reconnect attempt is under way, or the stream was picked back
    # up. Online renders nothing. Reconnect is a form posting to retry_url;
    # the host owns the phase and sends a new pill through a Turbo Stream.
    #
    # Adapted from @assistant-ui/elements-connection-state (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_connection_state(phase: "dropped", retry_url: "/runs/1/reconnect") %>
    # @example
    #   <%= assistant_ui_elements_connection_state(phase: "reconnecting", attempt: 3) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_connection_state

      PHASES = %w[online dropped reconnecting resumed].freeze
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "phase: is a plain string: online (renders nothing), dropped, reconnecting or resumed; it lands on data-phase.",
        "Reconnect is a form_with to retry_url:; with no retry_url the button renders disabled.",
        "attempt: shows in the reconnecting phase and resumed_tokens: in the resumed phase, only when given."
      ].freeze

      option :phase, :string, required: true, doc: "online, dropped, reconnecting or resumed."
      option :attempt, :integer, doc: "Reconnecting: the attempt number."
      option :resumed_tokens, :integer, doc: "Resumed: how many tokens arrived after the gap."
      option :retry_url, :string, doc: "Dropped: the URL the Reconnect form posts to; without it the button is disabled."

      part "assistant-ui-elements-connection-state", "The pill root",
           states: { "data-phase" => { condition: "the connection phase", values: %w[dropped reconnecting resumed] } }
      part "assistant-ui-elements-connection-state-icon", "The phase icon"
      part "assistant-ui-elements-connection-state-label", "The message"
      part "assistant-ui-elements-connection-state-retry", "The Reconnect button (dropped)"
      part "assistant-ui-elements-connection-state-meta", "The attempt or token count"

      def render? = %w[dropped reconnecting resumed].include?(phase.to_s)

      def root_attributes
        super({ "data-phase" => phase.to_s })
      end

      private

      def mono_class = SURFACES::MONO

      def dropped? = phase.to_s == "dropped"

      def reconnecting? = phase.to_s == "reconnecting"

      def resumed? = phase.to_s == "resumed"
    end
  end
end
