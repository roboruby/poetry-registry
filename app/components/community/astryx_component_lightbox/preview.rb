# frozen_string_literal: true

module Community
  module AstryxComponentLightbox
    class Preview < Poetry::Core::Preview::Base
      # A soft grey 4:3 picture with a frame mark, drawn inline so nothing loads.
      PICTURE = "data:image/svg+xml," + ERB::Util.url_encode(
        %(<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="900" viewBox="0 0 400 300"><rect width="400" height="300" fill="#808080" fill-opacity="0.12"/><g transform="translate(200 150)" fill="none" stroke="#808080" stroke-opacity="0.55" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"><rect x="-44" y="-44" width="88" height="88" rx="16"/><circle cx="18" cy="-18" r="2.5" fill="#808080" fill-opacity="0.55" stroke="none"/><path d="M-34 30 L-8 0 L10 18 L20 8 L34 24"/></g></svg>)
      )
      GALLERY = [
        [ "Backpack", "A backpack displayed on a neutral background." ],
        [ "Modern building", "A modern building with a contemporary architectural design." ],
        [ "Coastal shoreline with ocean waves", "A scenic coastline with waves rolling onto a sandy beach beneath a clear sky." ],
        [ "Illustrated lakeside landscape at sunset", "A stylized landscape illustration featuring pink clouds reflected over a calm lake at sunset." ]
      ].freeze

      def default
        lightbox = Component.new(id: "preview-lightbox", media: { src: PICTURE, alt: "Coastal shoreline with ocean waves",
                                                                  caption: GALLERY[2][1] })
        render_component(lightbox) { embed(Poetry::Ui::Button::Component.new(variant: :secondary, **lightbox.trigger_attributes)) { "View image" } }
      end

      def gallery
        lightbox = Component.new(id: "preview-gallery", media: GALLERY.map { |alt, caption| { src: PICTURE, alt: alt, caption: caption } })
        render_component(lightbox) { embed(Poetry::Ui::Button::Component.new(variant: :secondary, **lightbox.trigger_attributes)) { "Open gallery" } }
      end

      def zoom
        lightbox = Component.new(id: "preview-zoom", zoom: true,
                                 media: { src: PICTURE, alt: "Coastal shoreline with ocean waves",
                                          caption: "A scenic coastline. Double-click to zoom in and drag to pan." })
        render_component(lightbox) { embed(Poetry::Ui::Button::Component.new(variant: :secondary, **lightbox.trigger_attributes)) { "Zoom image" } }
      end
    end
  end
end
