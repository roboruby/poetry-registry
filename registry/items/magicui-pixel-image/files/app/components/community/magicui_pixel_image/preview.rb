# frozen_string_literal: true

module Community
  module MagicuiPixelImage
    class Preview < Poetry::Core::Preview::Base
      SRC = "https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=768&q=80"

      def default = render_component(src: SRC)
      def dense = render_component(src: SRC, grid: "8x8")
      def custom = render_component(src: SRC, custom_rows: 5, custom_cols: 5, grayscale_animation: false)
    end
  end
end
