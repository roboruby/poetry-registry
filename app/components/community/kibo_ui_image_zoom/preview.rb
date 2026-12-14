# frozen_string_literal: true

module Community
  module KiboUiImageZoom
    class Preview < Poetry::Core::Preview::Base
      PHOTO = "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1200&h=800&fit=crop"

      def default
        render_component { photo }
      end

      def dark_backdrop
        render_component(backdrop_class: "bg-black/80") { photo }
      end

      def margin
        render_component(zoom_margin: 100) { photo }
      end

      def zoomed
        render_component(zoomed: true) { photo }
      end

      private

      def photo
        tag.img(src: PHOTO, alt: "A ridge above the clouds", width: 1200, height: 800, class: "h-auto w-96")
      end
    end
  end
end
