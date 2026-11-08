# frozen_string_literal: true

module Community
  module MagicuiDotPattern
    class Preview < Poetry::Core::Preview::Base
      self.container_class = "relative h-80 w-full overflow-hidden rounded-lg border bg-background"

      def default = render_component(class: "[mask-image:radial-gradient(300px_circle_at_center,white,transparent)]")

      def glowing = render_component(width: 20, height: 20, cx: 10, cy: 10, glow: true, class: "[mask-image:radial-gradient(300px_circle_at_center,white,transparent)]")
    end
  end
end
