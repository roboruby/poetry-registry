# frozen_string_literal: true

module Community
  module AssistantUiElementsThinkingIndicator
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Thinking", elapsed: "4s", id: "thinking_preview")
      end
    end
  end
end
