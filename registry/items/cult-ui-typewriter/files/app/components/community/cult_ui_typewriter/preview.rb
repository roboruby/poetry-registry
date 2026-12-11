# frozen_string_literal: true

module Community
  module CultUiTypewriter
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(base_text: "Yo ", texts: [ "Testing 124", "Look at newcult.co", "Sick af" ])
      end

      def original_texts
        render_component
      end

      def slow_start
        render_component(delay: 3, texts: [ "One line", "Another line" ])
      end
    end
  end
end
