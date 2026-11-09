# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoning
    class Preview < Poetry::Core::Preview::Base
      TEXT = "The user wants a weekend plan, so start with what is fixed: they land late Friday.\n\n" \
             "Saturday should stay on foot near the viewpoint; Sunday can go further out."

      def default
        render_component(parts: [ { id: "r1", type: "reasoning", status: "complete", duration: 6, text: TEXT } ])
      end

      def streaming
        render_component(parts: [ { id: "r2", type: "reasoning", status: "running", text: TEXT } ])
      end

      def muted
        render_component(text: TEXT, duration: 3, variant: :muted, open: true)
      end
    end
  end
end
