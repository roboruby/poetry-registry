# frozen_string_literal: true

module Community
  module CultUiDitherImage
    class Preview < Poetry::Core::Preview::Base
      SRC = "https://www.cult-ui.com/images/gibli/gibli-4.jpg"

      def default = render_component(src: SRC, alt: "A still", size: :md, aspect_ratio: :square, class: "w-64") { "Dithered still" }
      def colour = render_component(src: SRC, alt: "A still", grayscale: 0, contrast: 80, aspect_ratio: :video, class: "w-64")
      def circle = render_component(src: SRC, alt: "A still", size: :sm, aspect_ratio: :square, rounded: "rounded-full", invert_on_dark: true, class: "w-64")

      def reveal
        render_component(src: SRC, alt: "", aspect_ratio: :square, rounded: false, size: :md,
                         reveal: { direction: "radial", from: 25, to: 75, class: "mx-auto size-56 rounded-xl" }) { "Radial" }
      end
    end
  end
end
