# frozen_string_literal: true

module Community
  module AssistantUiElementsEmptyState
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(greeting: "What should we work on?", url: "/messages", send_url: "/messages", suggestions: [
          { prompt: "Summarise this week's support tickets", title: "Summarise tickets", label: "this week" },
          { prompt: "Find the flaky tests in the last CI run", title: "Find flaky tests" }
        ])
      end
    end
  end
end
