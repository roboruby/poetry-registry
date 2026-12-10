# frozen_string_literal: true

module Community
  module CultUiAgentSuggestCardStack
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def three_suggestions
        render_component(
          width: 320, height: 220, header_title: "Suggestions", header_badge: "3", commit_button_text: "Apply",
          suggestions: [
            { title: "Update auth config", progress: 100, status: "success" },
            { title: "Fix type errors", progress: 65, status: "mixed", mixed_progress: { success: 2, error: 1 } },
            { title: "Add tests", progress: 0, status: "error" }
          ]
        )
      end
    end
  end
end
