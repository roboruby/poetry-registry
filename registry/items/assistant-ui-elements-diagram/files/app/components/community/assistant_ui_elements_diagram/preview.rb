# frozen_string_literal: true

module Community
  module AssistantUiElementsDiagram
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(title: "Request flow", expand_url: "/diagrams/request-flow") do
          '<svg viewBox="0 0 120 40" width="240" height="80" fill="none" stroke="currentColor"><rect x="2" y="10" width="30" height="20" rx="4"/><rect x="48" y="10" width="30" height="20" rx="4"/><path d="M32 20h16M78 20h16"/><rect x="92" y="10" width="26" height="20" rx="4"/></svg>'.html_safe
        end
      end
    end
  end
end
