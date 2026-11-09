# frozen_string_literal: true

module Community
  module AssistantUiElementsNumberTicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: 1234.5678, label: "tokens streamed")
      end
    end
  end
end
