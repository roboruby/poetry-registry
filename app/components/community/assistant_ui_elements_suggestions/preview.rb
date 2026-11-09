# frozen_string_literal: true

module Community
  module AssistantUiElementsSuggestions
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          suggestions: [ "Summarize this thread", "Draft a reply", "List the action items" ],
          selected: "Draft a reply",
          suggestion_url: "/threads/t1/suggestions"
        )
      end
    end
  end
end
