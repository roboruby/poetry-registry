# frozen_string_literal: true

module Community
  module AssistantUiElementsStreamingText
    class Preview < Poetry::Core::Preview::Base
      SEGMENTS = [ { text: "Streaming text lands one word at a time, and" }, { text: "fade_in", mono: true },
                   { text: "softens each arrival." } ].freeze

      def default
        render_component(segments: SEGMENTS, count: 99)
      end

      def streaming
        render_component(segments: SEGMENTS, count: 7, streaming: true)
      end
    end
  end
end
