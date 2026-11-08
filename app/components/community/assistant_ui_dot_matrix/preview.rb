# frozen_string_literal: true

module Community
  module AssistantUiDotMatrix
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(state: :thinking)
      end

      def success
        render_component(state: :success, class: "size-8")
      end
    end
  end
end
