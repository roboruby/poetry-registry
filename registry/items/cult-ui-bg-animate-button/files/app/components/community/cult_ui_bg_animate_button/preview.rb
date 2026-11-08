# frozen_string_literal: true

module Community
  module CultUiBgAnimateButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Button" }
      def spinning = render_component(gradient: :forest, animation: :spin) { "Get started" }
      def pulsing = render_component(gradient: :nebula, animation: :pulse, shadow: :deep) { "Upgrade" }
      def large = render_component(gradient: :sunset, animation: :"spin-slow", size: :lg, rounded: :xl) { "Book a demo" }
      def link = render_component(href: "/pricing", gradient: :ocean, animation: :"spin-fast") { "See pricing" }
      def disabled = render_component(gradient: :candy, animation: :spin, disabled: true) { "Sold out" }
    end
  end
end
