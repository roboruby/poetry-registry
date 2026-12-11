# frozen_string_literal: true

module Community
  module CultUiHeroStaticRadialGradient
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def configured
        shader = { colors: %w[#ed40b3 #adfa1e #6ef7cc], color_back: "#ffffff00", radius: 0.98, focal_distance: 0,
                   focal_angle: 0, falloff: 0.9, mixing: 0.7, distortion: 0, distortion_shift: 0, distortion_freq: 12,
                   grain_mixer: 1, grain_overlay: 0.5 }
        render_component(sr_title: "Composable hero", title: "Cursor for", subtitle: "Marketing",
                         description: "Human-in-the-loop marketing copy software that helps teams draft, review, " \
                                      "and ship high-converting campaigns with confidence.",
                         cta: { href: "#", label: "Try NewCopy for marketing" },
                         desktop_shader: shader, mobile_shader: shader)
      end
    end
  end
end
