# frozen_string_literal: true

module Community
  module CultUiStripeBgGuides
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(contained: true, class: "h-96 rounded-lg border")
      end

      def with_content
        render_component(column_count: 6, animation_duration: 8, glow_color: "var(--primary)", random_interval: 3000,
                         contained: true, class: "flex h-96 items-center justify-center rounded-lg border") { "Content above the guides" }
      end

      def solid_and_dark
        render_component(column_count: 5, solid_lines: [ 2, 4 ], dark_mode: true, direction: :random, easing: :linear,
                         contained: true, class: "h-96 rounded-lg border")
      end
    end
  end
end
