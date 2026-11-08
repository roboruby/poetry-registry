# frozen_string_literal: true

module Community
  module MotionPrimitivesImageComparison
    class Preview < Poetry::Core::Preview::Base
      LIGHT = "https://startup-template-sage.vercel.app/hero-light.png"
      DARK = "https://startup-template-sage.vercel.app/hero-dark.png"

      def default
        render_component(left_src: LIGHT, left_alt: "Light theme", right_src: DARK, right_alt: "Dark theme",
          enable_hover: true, slider_class: "w-0.5 bg-background/30 backdrop-blur-xs")
      end

      def spring = render_component(left_src: LIGHT, right_src: DARK, spring: :bouncy, position: 30)
    end
  end
end
