# frozen_string_literal: true

module Community
  module AssistantUiElementsLoadingState
    class Preview < Poetry::Core::Preview::Base
      def dots
        render_component(label: "Generating image")
      end

      def squares
        render_component(label: "Rendering chart", variant: "squares", tick: 4)
      end

      def rounded
        render_component(label: "Composing reply", variant: "rounded", tick: 13)
      end
    end
  end
end
