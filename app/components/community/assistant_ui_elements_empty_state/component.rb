# frozen_string_literal: true

module Community
  module AssistantUiElementsEmptyState
    # The first screen of a thread: a greeting, a few suggestion pills that
    # post their prompt, and the composer front and center. Each part rises
    # in with a short staggered fade (CSS keyframes; the end state is the
    # element's own, and reduced motion drops the animation).
    #
    # Adapted from assistant-ui's elements-empty-state (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example An empty thread
    #   <%= assistant_ui_elements_empty_state(greeting: "What should we work on?",
    #         suggestions: @suggestions, url: thread_messages_path(@thread), send_url: thread_messages_path(@thread)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_empty_state

      AGENT_RULES = [
        "suggestions: is an array of {prompt:, title:, label:} hashes; title: falls back to the prompt, label: is optional.",
        "A pill submits to url: with the prompt param; without url: the pills render disabled. send_url: is the composer's send button; without it the button is disabled."
      ].freeze

      PAPER = Community::AssistantUiElementsSurfacesHelper::PAPER
      INK_BUTTON = Community::AssistantUiElementsSurfacesHelper::INK_BUTTON

      option :greeting, :string, required: true, doc: "The heading."
      option :suggestions, ActiveModel::Type::Value.new, default: [], doc: "The pills, an array of {prompt:, title:, label:} hashes."
      option :placeholder, :string, default: "Ask anything", doc: "The composer's muted placeholder."
      option :url, :string, doc: "Where a chosen suggestion posts, as the prompt param; none renders the pills disabled."
      option :send_url, :string, doc: "Where the composer's send button posts; none renders it disabled."

      part "assistant-ui-elements-empty-state", "The centred column"
      part "assistant-ui-elements-empty-state-greeting", "The heading"
      part "assistant-ui-elements-empty-state-suggestions", "The wrapping row of pills"
      part "assistant-ui-elements-empty-state-suggestion", "One suggestion pill"
      part "assistant-ui-elements-empty-state-composer", "The pill-shaped composer"
      part "assistant-ui-elements-empty-state-placeholder", "The composer's placeholder"
      part "assistant-ui-elements-empty-state-send", "The send button"

      private

      def pills
        @pills ||= Array(suggestions).filter_map do |suggestion|
          suggestion = suggestion.to_h.with_indifferent_access
          prompt = suggestion[:prompt].to_s
          next if prompt.blank?

          [ prompt, suggestion[:title].presence || prompt, suggestion[:label].presence ]
        end
      end

      def pill_classes = "#{PAPER} #{css(:pill)}"
      def composer_classes = "#{PAPER} #{css(:composer)}"
      def send_classes = "#{INK_BUTTON} #{css(:send)}"
    end
  end
end
