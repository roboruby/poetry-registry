# frozen_string_literal: true

module Community
  module AssistantUiElementsOnboarding
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          steps: [
            { title: "Ask anything", body: "Type a question in plain words.", example: "What changed in our Q3 churn numbers?" },
            { title: "Attach your files", body: "Drop a PDF and refer to it by name.", example: "Summarise pricing.pdf in five bullets" }
          ],
          index: 0,
          next_url: "/onboarding/next",
          skip_url: "/onboarding/skip"
        )
      end
    end
  end
end
