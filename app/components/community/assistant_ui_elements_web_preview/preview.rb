# frozen_string_literal: true

module Community
  module AssistantUiElementsWebPreview
    class Preview < Poetry::Core::Preview::Base
      def ready
        render_component(origin: "https://preview.example.dev", loading: false, reload_url: "#", external_url: "https://example.com") do
          tag.div("Hello from the preview", class: "p-4 text-sm")
        end
      end

      def loading
        render_component(origin: "http://localhost:3000/orders", loading: true) do
          tag.div("Orders", class: "p-4 text-sm")
        end
      end
    end
  end
end
