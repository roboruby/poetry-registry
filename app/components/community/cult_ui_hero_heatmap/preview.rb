# frozen_string_literal: true

module Community
  module CultUiHeroHeatmap
    class Preview < Poetry::Core::Preview::Base
      ICON = "https://www.cult-ui.com/cult-icon.svg"
      DIAMOND = "https://shaders.paper.design/images/logos/diamond.svg"

      def default
        render_component(image: ICON)
      end

      def root_level_shader
        render_component(image: DIAMOND, angle: 45, color_back: "#0a0a0a", contour: 0.6, inner_glow: 0.6, noise: 0.1,
                         outer_glow: 0.4, scale: 0.8, speed: 1.2)
      end

      def configured
        render_component(image: DIAMOND, sr_title: "Composable hero", title: "Cursor for", subtitle: "Marketing",
                         description: "Human-in-the-loop marketing copy software that helps teams draft, review, " \
                                      "and ship high-converting campaigns with confidence.",
                         cta: { href: "#", label: "Try NewCopy for marketing" },
                         desktop_shader: { scale: 0.8, speed: 0.7, inner_glow: 0.6, outer_glow: 0.4 },
                         mobile_shader: { speed: 0.65 })
      end
    end
  end
end
