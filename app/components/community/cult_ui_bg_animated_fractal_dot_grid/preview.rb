# frozen_string_literal: true

module Community
  module CultUiBgAnimatedFractalDotGrid
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "h-96 rounded-lg")
      end

      def configured
        render_component(dot_size: 5.5, dot_spacing: 13, dot_opacity: 0.7, wave_intensity: 99, noise: false,
                         mouse_glow: false, class: "h-96 rounded-lg")
      end

      def with_content
        render_component(dot_color: "var(--chart-2)", glow_color: "var(--chart-4)", performance: :medium,
                         class: "flex h-96 items-center justify-center rounded-lg") { "Content above the grid" }
      end
    end
  end
end
