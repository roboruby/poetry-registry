# frozen_string_literal: true

module Community
  module MagicuiHexagonPattern
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(hexagons: [ [ 1, 1 ], [ 2, 3 ], [ 4, 2 ] ])
      end
    end
  end
end
