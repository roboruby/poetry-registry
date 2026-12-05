# frozen_string_literal: true

module Community
  module AssistantUiElementsToolError
    # One failed tool call: its name, target and attempt count, the error
    # message, and Skip and Retry actions. With retry_url: Retry is a form and
    # a small controller shows the retrying state at once; with skip_url: Skip
    # is a form. Once the attempts are used up (attempt >= max_attempts) Retry
    # is disabled and dimmed.
    #
    # Adapted from @assistant-ui/elements-tool-error (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_tool_error(name: "web_fetch", target: "https://example.com", message: "HTTP 503",
    #         attempt: 2, max_attempts: 3, retry_url: "/tool_calls/tc_1/retry", skip_url: "/tool_calls/tc_1/skip") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_tool_error

      CONTROLLER = :"community--assistant-ui-elements-tool-error"
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "retry_url: and skip_url: receive a POST; absent, Retry is an inert button and Skip is disabled.",
        "retrying: is the server's state; answer the retry POST with a Turbo Stream replacing the card (its id: option).",
        "Retry is disabled and dimmed when attempt: has reached max_attempts:; raise max_attempts: to offer another try."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :submitted, on: "submit"
            action :ended, on: "turbo:submit-end"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :name, :string, required: true, doc: "The tool's name."
      option :target, :string, required: true, doc: "What the call was aimed at (a URL, a command)."
      option :message, :string, required: true, doc: "The error message."
      option :attempt, :integer, required: true, doc: "The attempt that failed."
      option :max_attempts, :integer, required: true, doc: "How many attempts are allowed."
      option :retrying, :boolean, default: false, doc: "A retry is running: Retry disables and spins."
      option :retry_url, :string, default: nil, doc: "POST target for Retry."
      option :skip_url, :string, default: nil, doc: "POST target for Skip; absent disables it."
      option :id, :string, default: nil, doc: "DOM id for the card."

      part "assistant-ui-elements-tool-error", "The card (data-retrying, data-exhausted)",
           states: { "data-retrying" => { condition: "always", values: %w[true false] },
                     "data-exhausted" => { condition: "always; true once attempt has reached max_attempts", values: %w[true false] } }
      part "assistant-ui-elements-tool-error-icon", "The alert icon"
      part "assistant-ui-elements-tool-error-name", "The tool name"
      part "assistant-ui-elements-tool-error-target", "The target"
      part "assistant-ui-elements-tool-error-attempt", "The attempt count"
      part "assistant-ui-elements-tool-error-message", "The error message"
      part "assistant-ui-elements-tool-error-skip", "The skip button"
      part "assistant-ui-elements-tool-error-retry", "The retry button"

      # The attempts are used up: nothing is left to retry.
      def exhausted? = attempt.to_i >= max_attempts.to_i

      def root_attributes
        attrs = { "data-retrying" => retrying.to_s, "data-exhausted" => exhausted?.to_s }
        attrs[:id] = id if id.present?
        super(**attrs)
      end

      private

      def target_data(name, **more)
        { "#{CONTROLLER.to_s.tr("-", "_")}_target": name }.merge(more)
      end

      def field = SURFACES::FIELD
      def mono = SURFACES::MONO
    end
  end
end
