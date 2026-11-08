# frozen_string_literal: true

module Community
  module MagicuiFlickeringGrid
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(square_size: 4, grid_gap: 6, max_opacity: 0.4, class: "h-64")
      end
    end
  end
end
