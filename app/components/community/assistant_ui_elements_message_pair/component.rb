# frozen_string_literal: true

module Community
  module AssistantUiElementsMessagePair
    # A message pair: the user's line (a paper bubble, or flat text at the
    # end) above the assistant's streaming reply, with copy and regenerate
    # actions that appear while the reply is hovered or focused. The reply
    # composes assistant-ui-elements-streaming-text: the first
    # visible_words of words fade in, and while streaming the newest two
    # take the chart colour with a caret after them. The host streams by
    # replacing the pair (Turbo Stream, DOM id message_<id>) with a higher
    # visible_words; the root's data-status is "running" while streaming.
    #
    # copy: true shows a copy button that writes the shown words to the
    # clipboard in the browser; regenerate_url: shows a regenerate button
    # that posts there. Without either the actions row is not rendered,
    # and while the reply streams the row is empty and keeps its height.
    # A press of regenerate moves focus to the reply first, so focus is
    # still in the reply when the stream takes the button away.
    #
    # Adapted from @assistant-ui/elements-message-pair (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces (PAPER, GHOST_BUTTON),
    # assistant-ui-elements-range (take) and
    # assistant-ui-elements-streaming-text.
    #
    # @example
    #   <%= assistant_ui_elements_message_pair(user_message: "Hi", words: %w[Hello there], visible_words: 2,
    #         copy: true, regenerate_url: regenerate_message_path(message), id: message.id) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_message_pair

      CONTROLLER = :"community--assistant-ui-elements-message-pair"
      VARIANTS = %w[bubble flat].freeze

      AGENT_RULES = [
        "words: is the reply's word list; visible_words: how many are shown. Raise visible_words and replace the pair " \
        "by Turbo Stream (DOM id message_<id>) to stream; streaming: true colours the newest two and shows the caret.",
        "copy: true copies the shown words in the browser; regenerate_url: is where the regenerate button posts.",
        "Neither button is drawn while streaming: is true; render the finished pair with streaming: false to bring them back."
      ].freeze

      use_stimulus do
        on :root do
          controller(CONTROLLER, if: :actions?) { register }
        end
        on :copy do
          controller(CONTROLLER, if: :copy) { action :copy, on: "click" }
        end
        on :regenerate do
          controller(CONTROLLER, if: :actions?) { action :hold, on: "click" }
        end
      end

      option :user_message, :string, required: true, doc: "The user's line."
      option :words, ActiveModel::Type::Value.new, required: true, doc: "The reply's words, an array of strings."
      option :visible_words, :integer, required: true, doc: "How many words are shown; clamped to the word count."
      option :streaming, :boolean, default: false, doc: "Colours the newest two words and shows the caret; data-status running."
      option :variant, :string, default: "bubble", doc: "\"bubble\" (a paper bubble) or \"flat\" (plain text at the end)."
      option :copy, :boolean, default: false, doc: "Shows the copy button, which copies the shown words."
      option :regenerate_url, :string, doc: "Where the regenerate button posts; without it the button is not rendered."
      option :id, :string, doc: "The message's id; the root's DOM id is message_<id>."

      part "assistant-ui-elements-message-pair", "The pair's column",
           states: { "data-status" => { condition: "whether the reply is streaming", values: %w[running complete] } }
      part "assistant-ui-elements-message-pair-user", "The user's line",
           states: { "data-variant" => { condition: "always", values: VARIANTS } }
      part "assistant-ui-elements-message-pair-assistant", "The reply and its actions; it takes focus from script (tabindex -1)"
      part "assistant-ui-elements-message-pair-actions", "The hover-revealed actions row"
      part "assistant-ui-elements-message-pair-copy", "The copy button"
      part "assistant-ui-elements-message-pair-regenerate", "The regenerate button"

      def before_render
        return if VARIANTS.include?(variant.to_s)

        raise ArgumentError, "variant: must be one of #{VARIANTS.join(", ")}"
      end

      def root_attributes
        own = { "data-status" => streaming ? "running" : "complete" }
        own["id"] = "message_#{id}" if id.present?
        super(own)
      end

      private

      def shown = @shown ||= Community::AssistantUiElementsRangeHelper.take(Array(words).map(&:to_s), visible_words.to_i)

      def segments = [ { text: shown.join(" ") } ]

      def actions? = copy || regenerate_url.present?

      def user_attributes
        element_attributes(:user, { "data-variant" => variant.to_s, "class" => css(:"user_#{variant}") })
      end

      def copy_attributes
        element_attributes(:copy, { "type" => "button", "aria-label" => "Copy response" })
      end

      def regenerate_attributes
        element_attributes(:regenerate, { "type" => "submit", "aria-label" => "Regenerate response" })
      end
    end
  end
end
