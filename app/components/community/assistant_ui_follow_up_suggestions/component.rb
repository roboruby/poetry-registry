# frozen_string_literal: true

module Community
  module AssistantUiFollowUpSuggestions
    # A row of prompt chips under the last answer of a thread: each chip
    # is a suggestion's title (or its prompt) with an optional muted
    # label, and pressing it posts the prompt to the host's url:. The row
    # never wraps; when it overflows it scrolls sideways with a hidden
    # scrollbar, and the edge with more chips behind it fades out (right
    # to left aware). Renders nothing when there are no suggestions; the
    # host leaves it out (or removes it by Turbo Stream) while a run is
    # going and on an empty thread.
    #
    # Adapted from assistant-ui's follow-up-suggestions (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Under the thread, posting to the messages route
    #   <%= assistant_ui_follow_up_suggestions(suggestions: @thread.suggestions,
    #                                          url: thread_messages_path(@thread), id: dom_id(@thread, :suggestions)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_follow_up_suggestions

      AGENT_RULES = [
        "suggestions: is an array of {prompt:, title:, label:} hashes; title: falls back to the prompt, label: is optional.",
        "A chip submits the form to url: with the chosen prompt in the prompt param. Do not render it while the thread is running or empty."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-follow-up-suggestions" do
            register
            action :update, on: :scroll
          end
        end
      end

      option :suggestions, ActiveModel::Type::Value.new, default: [], doc: "The chips, an array of {prompt:, title:, label:} hashes."
      option :url, :string, required: true, doc: "Where a chosen prompt posts, as the prompt param."

      part "assistant-ui-follow-up-suggestions", "The horizontal scroller whose edges fade while chips hide behind them",
           states: { "data-fade-left" => { condition: "chips are hidden past the left edge", values: %w[true] },
                     "data-fade-right" => { condition: "chips are hidden past the right edge", values: %w[true] } }
      part "assistant-ui-follow-up-suggestions-row", "The form holding the chips in one centred row"
      part "assistant-ui-follow-up-suggestions-chip", "One suggestion's submit button"
      part "assistant-ui-follow-up-suggestions-label", "A chip's muted label after its title"

      def render? = chips.any?

      private

      # Each suggestion as [prompt, title, label], dropping any without a prompt.
      def chips
        @chips ||= Array(suggestions).filter_map do |suggestion|
          suggestion = suggestion.to_h.with_indifferent_access
          prompt = suggestion[:prompt].to_s
          next if prompt.blank?

          [ prompt, suggestion[:title].presence || prompt, suggestion[:label].presence ]
        end
      end
    end
  end
end
