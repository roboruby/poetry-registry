# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageTiming
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          stats: [ { label: "ttft", value: "380ms" }, { label: "total", value: "4.2s" }, { label: "tokens", value: "2,318" } ],
          streaming: false
        )
      end

      def streaming
        render_component(
          stats: [ { label: "ttft", value: "412ms" }, { label: "tok/s", value: "38.6" } ],
          streaming: true
        )
      end
    end
  end
end
