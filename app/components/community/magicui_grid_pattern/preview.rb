# frozen_string_literal: true

module Community
  module MagicuiGridPattern
    class Preview < Poetry::Core::Preview::Base
      self.container_class = "relative h-80 w-full overflow-hidden rounded-lg border bg-background"

      def default = render_component

      def squares = render_component(squares: [ [ 4, 4 ], [ 5, 1 ], [ 8, 2 ], [ 5, 3 ], [ 5, 5 ], [ 10, 10 ], [ 12, 15 ] ])

      def dashed = render_component(width: 24, height: 24, stroke_dasharray: "4 2")
    end
  end
end
