# frozen_string_literal: true

module Community
  module AssistantUiElementsConnectionState
    class Preview < Poetry::Core::Preview::Base
      def dropped
        render_component(phase: "dropped", retry_url: "/runs/1/reconnect")
      end

      def reconnecting
        render_component(phase: "reconnecting", attempt: 3)
      end

      def resumed
        render_component(phase: "resumed", resumed_tokens: 412)
      end
    end
  end
end
