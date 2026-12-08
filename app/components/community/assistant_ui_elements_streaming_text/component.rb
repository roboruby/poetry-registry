# frozen_string_literal: true

module Community
  module AssistantUiElementsStreamingText
    # A paragraph whose words arrive softly. The shown words are the first
    # `count` of the segments' words (each segment's text split on a space,
    # empty strings kept); while streaming, the last two take the chart
    # colour and a caret pulses after them. The host streams by sending the
    # paragraph again with a higher count, by its id: only the new words
    # fade in, on a morph because the old word elements stay, and on a
    # replace because the controller ends the fade on the words the
    # paragraph with that id already showed.
    #
    # Adapted from assistant-ui's elements-streaming-text (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_streaming_text(segments: [{ text: "Hello there" }], count: 2, streaming: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_streaming_text

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-streaming-text" do
            register
          end
        end
      end

      option :segments, ActiveModel::Type::Value.new, required: true, doc: "[{text:, mono:}], symbol or string keys."
      option :count, ActiveModel::Type::Value.new, required: true, doc: "How many words to show; clamped to the word count."
      option :streaming, :boolean, default: false, doc: "Colours the last two words and shows the caret."

      part "assistant-ui-elements-streaming-text", "The paragraph",
           states: { "data-status" => { condition: "whether the run is streaming", values: %w[running complete] } }
      part "assistant-ui-elements-streaming-text-word", "One word, fading in"
      part "assistant-ui-elements-streaming-text-word-inner", "The word's text",
           states: { "data-fresh" => { condition: "one of the newest two words while streaming" } }
      part "assistant-ui-elements-streaming-text-caret", "The pulsing caret while streaming"

      def root_attributes
        super("data-status" => streaming ? "running" : "complete")
      end

      def call
        element_tag(:p, **root_attributes) do
          safe_join(shown.each_with_index.map { |(word, mono), i| word_tag(word, mono, i) } + [ caret ])
        end
      end

      private

      def words
        Array(segments).flat_map do |segment|
          segment = segment.to_h.with_indifferent_access
          segment[:text].to_s.split(" ", -1).map { |word| [ word, segment[:mono] ? true : false ] }
        end
      end

      def shown = @shown ||= Community::AssistantUiElementsRangeHelper.take(words, count)

      def word_tag(word, mono, index)
        fresh = streaming && shown.length - 1 - index < 2
        inner = element_tag(:span, **element_attributes(:word_inner,
          { "class" => class_names(css(:word_inner), mono && css(:mono)), "data-fresh" => (fresh ? "" : nil) })) { word }
        element_tag(:span, **element_attributes(:word)) { safe_join([ inner, " " ]) }
      end

      def caret
        return "".html_safe unless streaming && shown.any?

        element_tag(:span, "", **element_attributes(:caret, { "aria-hidden" => "true" }))
      end
    end
  end
end
