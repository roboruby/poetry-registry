# frozen_string_literal: true

module Community
  module MagicuiLens
    class Preview < Poetry::Core::Preview::Base
      PHOTO = "https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=600"

      def default
        render_component(zoom_factor: 2, lens_size: 150) { helpers.image_tag(PHOTO, alt: "A lake below mountains", class: "block w-full") }
      end

      def static
        render_component(static: true, position: { x: 150, y: 120 }, zoom_factor: 2) { helpers.image_tag(PHOTO, alt: "A lake below mountains", class: "block w-full") }
      end
    end
  end
end
