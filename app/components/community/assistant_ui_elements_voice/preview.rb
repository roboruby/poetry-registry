# frozen_string_literal: true

module Community
  module AssistantUiElementsVoice
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(state: :listening)
      end

      def speaking
        render_component(state: :speaking, variant: :violet, volume: 0.6, class: "size-32")
      end
    end
  end
end
