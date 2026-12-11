# frozen_string_literal: true

module Community
  module CultUiHeroLiquidMetal
    class Preview < Poetry::Core::Preview::Base
      ICON = "https://www.cult-ui.com/cult-icon.svg"
      DIAMOND = "https://shaders.paper.design/images/logos/diamond.svg"

      def default
        render_component(image: ICON)
      end

      def root_level_shader
        render_component(image: DIAMOND, width: 1280, height: 720, color_back: "#ffffff00", color_tint: "#2c5d72",
                         repetition: 6, softness: 0.8, shift_red: 1, shift_blue: -1, distortion: 0.4, contour: 0.4,
                         angle: 0, speed: 1, scale: 0.6)
      end

      def configured
        render_component(image: DIAMOND, sr_title: "Composable hero", title: "Cursor for", subtitle: "Marketing",
                         description: "Human-in-the-loop marketing copy software that helps teams draft, review, " \
                                      "and ship high-converting campaigns with confidence.",
                         cta: { href: "#", label: "Try NewCopy for marketing" },
                         desktop_shader: { scale: 0.8, speed: 0.7, repetition: 7, softness: 0.9, distortion: 0.3,
                                           color_tint: "#4f46e5" },
                         mobile_shader: { speed: 0.65, scale: 0.78, color_tint: "#0ea5e9" })
      end
    end
  end
end
