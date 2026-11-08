# frozen_string_literal: true

module Community
  module CultUiGradientHeading
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Gradient Heading" }
      def secondary = render_component(variant: :secondary, size: :lg) { "Release notes" }
      def pink = render_component(variant: :pink, size: :lg) { "Release notes" }
      def light = render_component(variant: :light, size: :lg, class: "rounded-lg bg-primary p-6 dark:bg-card") { "Built in the open" }
      def display = render_component(size: :xxl, weight: :black, tag: :h1) { "Gradient Heading" }
      def thin = render_component(size: :xl, weight: :thin) { "Quiet and wide" }
    end
  end
end
