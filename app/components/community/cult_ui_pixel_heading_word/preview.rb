# frozen_string_literal: true

module Community
  module CultUiPixelHeadingWord
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Pixel Fonts", show_label: true, class: "text-5xl tracking-tight")
      end

      def swap
        render_component(text: "Swap on hover", initial_font: :square, hover_font: :circle, show_label: true,
                         class: "text-5xl tracking-tight")
      end

      def level
        render_component(heading_level: :h2, cycle_interval: 200, class: "text-4xl") { "Cycle on hover" }
      end
    end
  end
end
