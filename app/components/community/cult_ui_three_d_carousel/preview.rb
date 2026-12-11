# frozen_string_literal: true

module Community
  module CultUiThreeDCarousel
    class Preview < Poetry::Core::Preview::Base
      KEYWORDS = %w[night city sky sunset sunrise winter skyscraper building cityscape architecture street lights
                    downtown bridge].freeze

      # The original's fourteen pictures, one per keyword.
      def default
        render_component(images: KEYWORDS.map { |keyword| { src: "https://picsum.photos/200/300?#{keyword}", alt: keyword } })
      end

      # Six pictures: the ring keeps its size, so each face is wider.
      def six_pictures
        render_component(label: "Evening", images: KEYWORDS.first(6).map { |keyword| { src: "https://picsum.photos/200/300?#{keyword}", alt: keyword } })
      end
    end
  end
end
