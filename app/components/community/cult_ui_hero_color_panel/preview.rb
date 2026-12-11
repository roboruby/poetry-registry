# frozen_string_literal: true

module Community
  module CultUiHeroColorPanel
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def configured
        render_component(sr_title: "Composable hero", title: "Cursor for", subtitle: "Marketing",
                         description: "Human-in-the-loop marketing copy software that helps teams draft, review, " \
                                      "and ship high-converting campaigns with confidence.",
                         cta: { href: "#", label: "Try NewCopy for marketing" },
                         desktop_shader: { colors: %w[#ed40b3 #6ef7cc #adfa1e #b054de], speed: 4, scale: 0.96 },
                         mobile_shader: { colors: %w[#ed40b3 #6ef7cc #adfa1e #b054de], speed: 4, scale: 0.96 })
      end
    end
  end
end
