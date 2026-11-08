# frozen_string_literal: true

module Community
  module ManifestHero
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(logo1: { text: "Acme" }, title: "Build beautiful chat experiences with Manifest UI",
          subtitle: "Create beautiful chat experiences with our comprehensive component library designed for agentic applications.",
          primary_button: { label: "Get Started" }, secondary_button: { label: "GitHub" })
      end

      def two_logos
        render_component(logo1: { text: "Acme" }, logo2: { text: "Beta" }, title: "Acme x Beta", subtitle: "Two logos with a separator.",
          primary_button: { label: "Get Started" })
      end
    end
  end
end
