# frozen_string_literal: true

module Community
  module MagicuiAnimatedGridPattern
    class Preview < Poetry::Core::Preview::Base
      self.container_class = "relative h-80 w-full overflow-hidden rounded-lg border bg-background"

      def default = render_component

      def skewed
        render_component(num_squares: 30, max_opacity: 0.1, duration: 3, repeat_delay: 1,
                         class: "[mask-image:radial-gradient(500px_circle_at_center,white,transparent)] inset-x-0 inset-y-[-30%] h-[200%] skew-y-12")
      end

      def dashed = render_component(width: 24, height: 24, stroke_dasharray: 4, num_squares: 40, max_opacity: 0.3)
    end
  end
end
