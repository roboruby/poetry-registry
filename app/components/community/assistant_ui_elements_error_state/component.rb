# frozen_string_literal: true

module Community
  module AssistantUiElementsErrorState
    # A soft red alert for a failed run: a title, a detail line and a Retry
    # button. Retry is a form posting to retry_url; on submit a small
    # controller swaps to the Retrying status (a spinning icon and a
    # shimmering label) at once, while the host's request goes. The host
    # answers with a fresh render (retrying: true, then the result) through a
    # Turbo Stream. Without retry_url the button is disabled.
    #
    # Adapted from @assistant-ui/elements-error-state (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_error_state(title: "The model stopped responding", detail: "The request timed out.", retry_url: "/runs/12/retry") %>
    # @example
    #   <%= assistant_ui_elements_error_state(title: "The model stopped responding", detail: "The request timed out.", retrying: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_error_state

      CONTROLLER = :"community--assistant-ui-elements-error-state"

      AGENT_RULES = [
        "retrying: true renders only the Retrying status (role status); otherwise the alert (role alert).",
        "Retry is a form_with to retry_url:; with no retry_url the button renders disabled.",
        "With retry_url the Retrying view is also rendered, hidden; the controller shows it on submit."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register if: :swappable?
            action :retry, on: "submit", if: :swappable?
            action :morphed, on: "turbo:morph-element", if: :swappable?
          end
        end
        on :error_view do
          controller(CONTROLLER) { target :error_view }
        end
        on :retrying_view do
          controller(CONTROLLER) { target :retrying_view }
        end
      end

      option :title, :string, required: true, doc: "The headline."
      option :detail, :string, required: true, doc: "The line under it."
      option :retrying, :boolean, default: false, doc: "Show the Retrying status instead of the alert."
      option :retry_url, :string, doc: "The URL the Retry form posts to; without it the button is disabled."

      part "assistant-ui-elements-error-state", "The root",
           states: { "data-state" => { condition: "the view shown", values: %w[error retrying] } }
      part "assistant-ui-elements-error-state-error", "The alert view"
      part "assistant-ui-elements-error-state-retrying", "The Retrying view"
      part "assistant-ui-elements-error-state-icon", "The alert icon"
      part "assistant-ui-elements-error-state-title", "The title"
      part "assistant-ui-elements-error-state-detail", "The detail"
      part "assistant-ui-elements-error-state-retry", "The Retry button"
      part "assistant-ui-elements-error-state-spinner", "The Retrying spinner"

      def root_attributes
        super({ "role" => retrying ? "status" : "alert", "data-state" => retrying ? "retrying" : "error" })
      end

      private

      def swappable? = !retrying && retry_url.present?

      def show_error? = !retrying

      def show_retrying? = retrying || retry_url.present?

      def error_hidden? = retrying

      def retrying_hidden? = !retrying

      def view_attributes(part, slot, hidden)
        attrs = { "class" => css(part), "data-slot" => slot }
        attrs["hidden"] = "hidden" if hidden
        element_attributes(part, attrs)
      end
    end
  end
end
