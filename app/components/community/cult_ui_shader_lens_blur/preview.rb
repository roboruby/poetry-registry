# frozen_string_literal: true

module Community
  module CultUiShaderLensBlur
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def solid_circle
        render_component(variation: :solid_circle, enable_hover: false, height: 320)
      end

      def hollow_circle_in_theme_colours
        render_component(variation: :hollow_circle, invert_mouse: false,
                         colors: [ "var(--chart-1)", "var(--chart-2)", "var(--chart-3)", "var(--chart-4)" ])
      end
    end
  end
end
