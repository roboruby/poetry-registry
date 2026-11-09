# frozen_string_literal: true

module Community
  module AssistantUiElementsReadAloud
    class Preview < Poetry::Core::Preview::Base
      WORDS = "The quarterly numbers came in above plan, driven mostly by the new self serve tier and lower churn in the second month.".split.freeze

      def default
        render_component(words: WORDS, spoken_index: 7, playing: true, rate: 1.25, elapsed: "0:04", duration: "0:11")
      end

      def paused
        render_component(words: WORDS, spoken_index: 0, playing: false, rate: 1, elapsed: "0:00", duration: "0:11")
      end
    end
  end
end
