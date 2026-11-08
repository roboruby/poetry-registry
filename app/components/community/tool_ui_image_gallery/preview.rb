# frozen_string_literal: true

module Community
  module ToolUiImageGallery
    class Preview < Poetry::Core::Preview::Base
      IMAGES = [
        { id: "1", src: "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=800", alt: "A road through hills at dusk",
          width: 1600, height: 1067, title: "Hill road", caption: "Golden hour", source: { label: "Unsplash", url: "https://unsplash.com" } },
        { id: "2", src: "https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800", alt: "A lake below mountains",
          width: 1067, height: 1600, title: "Mountain lake" },
        { id: "3", src: "https://images.unsplash.com/photo-1470770841072-f978cf4d019e?w=800", alt: "A cabin by a lake", width: 1600, height: 1600 }
      ].freeze

      def default
        render_component(id: "preview", title: "Landscapes", description: "Three results", images: IMAGES)
      end
    end
  end
end
