# frozen_string_literal: true

module Community
  module AssistantUiElementsToolError
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          name: "web_fetch", target: "https://api.github.com/repos/rails/rails/releases",
          message: "HTTP 503 Service Unavailable after 30s", attempt: 2, max_attempts: 3,
          retry_url: "/tool_calls/tc_1/retry", skip_url: "/tool_calls/tc_1/skip"
        )
      end
    end
  end
end
