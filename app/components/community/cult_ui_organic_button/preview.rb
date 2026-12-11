# frozen_string_literal: true

module Community
  module CultUiOrganicButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(href: "#", label: "Get started")
      def small = render_component(href: "#", label: "Small", size: :sm)
      def large = render_component(href: "#", label: "Large", size: :lg, variant_color: :dither)
      def secondary = render_component(href: "#", label: "Secondary", variant_color: :secondary)
      def toggle_off = render_component(href: "#", label: "Toggle", variant_color: :toggle_off)
    end
  end
end
