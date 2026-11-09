# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageQueue
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          running: "Summarising the three vendor proposals into one table",
          queued: [ { id: "q1", text: "Then draft an email to the team" }, { id: "q2", text: "Flag anything over budget" } ],
          cancel_url: "/queue"
        )
      end
    end
  end
end
