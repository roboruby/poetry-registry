# frozen_string_literal: true

module Community
  module AssistantUiElementsMessagePair
    class Preview < Poetry::Core::Preview::Base
      WORDS = "Pack layers for Lisbon in March: mornings are cool, afternoons warm up to about eighteen degrees, " \
              "and a light rain shell covers the odd shower.".split(" ").freeze
      QUESTION = "What should I pack for Lisbon in March?"

      def default
        render_component(user_message: QUESTION, words: WORDS, visible_words: WORDS.length, copy: true,
                         regenerate_url: "/messages/m1/regenerate", id: "m1")
      end

      def streaming
        render_component(user_message: QUESTION, words: WORDS, visible_words: 9, streaming: true, variant: "flat")
      end
    end
  end
end
