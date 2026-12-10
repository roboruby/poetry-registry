# frozen_string_literal: true

module Community
  module AstryxComponentText
    class Preview < Poetry::Core::Preview::Base
      LONG = "The design system provides a consistent set of typography tokens, spacing scales, and color " \
             "palettes that ensure every surface in the product feels cohesive."

      def default = render_component(type: :body) { "Body: The bulk of content" }
      def supporting = render_component(type: :supporting) { "Supporting: Helper text" }
      def clamped = render_component(max_lines: 2, class: "max-w-72") { LONG }
    end
  end
end
