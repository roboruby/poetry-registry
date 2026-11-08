# frozen_string_literal: true

module Community
  module AssistantUiFollowUpSuggestions
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(url: "/messages", suggestions: [
          { prompt: "Explain it more simply", title: "Simpler" },
          { prompt: "Give me a code example", title: "Show code", label: "in Ruby" },
          { prompt: "What are the trade-offs?" }
        ])
      end
    end
  end
end
