# frozen_string_literal: true

module Community
  module CultUiHeroDithering
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def configured
        render_component(sr_title: "Composable hero", title: "Cursor for", subtitle: "Marketing",
                         description: "Human-in-the-loop marketing copy software that helps teams draft, review, " \
                                      "and ship high-converting campaigns with confidence.",
                         cta: { href: "#", label: "Try NewCopy for marketing" },
                         desktop_shader: { color_front: "#8b5cf6", scale: 0.8, speed: 0.7 },
                         mobile_shader: { color_front: "#8b5cf6", speed: 0.65 })
      end
    end
  end
end
