# frozen_string_literal: true

module Community
  module AssistantUiImage
    class Preview < Poetry::Core::Preview::Base
      SAMPLE = "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800"

      def default
        render_component(part: { id: "img_1", type: "image", src: SAMPLE, name: "mountain-dawn.jpg", status: "complete" },
          source: { label: "Unsplash", url: "https://unsplash.com" }, actions: true)
      end

      def running
        render_component(part: { id: "img_2", type: "image", name: "lighthouse.png", status: "running" })
      end
    end
  end
end
