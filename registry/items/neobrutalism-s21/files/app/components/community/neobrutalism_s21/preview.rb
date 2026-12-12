# frozen_string_literal: true

module Community
  module NeobrutalismS21
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(size: 200)
      def with_stroke = render_component(size: 200, stroke: "var(--foreground)", stroke_width: 2)
      def custom_width_and_height = render_component(width: 180, height: 210, stroke: "var(--foreground)", stroke_width: 2)
    end
  end
end
