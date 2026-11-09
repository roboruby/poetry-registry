# frozen_string_literal: true

module Community
  module AssistantUiElementsTypingIndicator
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(variant: "bubble")
      end

      def bare
        render_component(variant: "bare")
      end
    end
  end
end
