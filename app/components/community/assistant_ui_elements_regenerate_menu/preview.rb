# frozen_string_literal: true

module Community
  module AssistantUiElementsRegenerateMenu
    class Preview < Poetry::Core::Preview::Base
      MODELS = [
        { id: "sonnet", label: "Claude Sonnet", detail: "balanced" },
        { id: "opus", label: "Claude Opus", detail: "deepest" },
        { id: "haiku", label: "Claude Haiku", detail: "fastest" }
      ].freeze

      def default
        render_component(options: MODELS, current_id: "sonnet", open: true, pick_url: "/messages/m1/regenerate")
      end

      def closed
        render_component(options: MODELS, current_id: "opus", pick_url: "/messages/m1/regenerate")
      end

      def display_only
        render_component(options: MODELS, current_id: "haiku", open: true, toggle: false)
      end
    end
  end
end
