# frozen_string_literal: true

module Community
  module CultUiCanvasFractalGrid
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "h-96 rounded-lg bg-background")
      end

      def with_gradient
        render_component(enable_gradient: true, gradient_animation_duration: 10, class: "h-96 rounded-lg bg-background")
      end

      def with_content
        render_component(enable_gradient: true, dot_color: "var(--chart-2)", glow_color: "var(--chart-4)",
                         performance: :medium,
                         class: "flex h-96 items-center justify-center rounded-lg bg-background") { "Content above the grid" }
      end
    end
  end
end
