# frozen_string_literal: true

module Community
  module AssistantUiElementsErrorState
    class Preview < Poetry::Core::Preview::Base
      def error
        render_component(title: "The model stopped responding", detail: "The request timed out after 60 seconds. Nothing was charged.", retry_url: "/runs/12/retry")
      end

      def retrying
        render_component(title: "The model stopped responding", detail: "The request timed out after 60 seconds.", retrying: true)
      end

      def without_retry
        render_component(title: "Rate limit reached", detail: "Try again in a minute, or switch to a smaller model.")
      end
    end
  end
end
