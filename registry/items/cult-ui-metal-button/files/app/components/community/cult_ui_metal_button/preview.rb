# frozen_string_literal: true

module Community
  module CultUiMetalButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Continue" }
      def outline = render_component(variant: :outline) { "Outline" }
      def gold = render_component(variant: :outline, preset: :gold) { "Gold" }
      def silver = render_component(variant: :secondary, preset: :silver) { "Silver" }
      def circle = render_component(variant: :outline, metal_variant: :circle) { "Circle" }
      def paused = render_component(variant: :outline, paused: true) { "Paused" }
    end
  end
end
