# frozen_string_literal: true

module Community
  module AssistantUiElementsImageGallery
    class Preview < Poetry::Core::Preview::Base
      IMAGES = [
        { id: "peaks", src: "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800", alt: "Mountain peaks above the clouds",
          caption: "Above the clouds", source: { label: "Unsplash", url: "https://unsplash.com" } },
        { id: "lake", src: "https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800", alt: "A lake under mountains",
          caption: "Still water", source: { label: "Unsplash", url: "https://unsplash.com" } },
        { id: "forest", src: "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800", alt: "Sunlight through a forest",
          caption: "Forest light", source: { label: "Unsplash", url: "https://unsplash.com" } }
      ].freeze

      def default = render_component(images: IMAGES)

      def overflow = render_component(images: IMAGES.cycle.first(8).each_with_index.map { |image, index| image.merge(id: "#{image[:id]}-#{index}") }, max_visible: 4)
    end
  end
end
