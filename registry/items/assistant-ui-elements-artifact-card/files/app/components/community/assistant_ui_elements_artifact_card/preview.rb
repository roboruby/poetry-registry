# frozen_string_literal: true

module Community
  module AssistantUiElementsArtifactCard
    class Preview < Poetry::Core::Preview::Base
      def finished
        render_component(title: "Q3 launch plan", meta: "Document · 1,240 words · v3")
      end

      def generating
        render_component(title: "Q3 launch plan", generating: true, words: 412)
      end
    end
  end
end
