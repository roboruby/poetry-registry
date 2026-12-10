# frozen_string_literal: true

module Community
  module AstryxComponentLink
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(href: "#", standalone: true) { "Documentation" }
      def external = render_component(href: "https://github.com", external: true, standalone: true) { "GitHub" }
      def disabled = render_component(href: "#", disabled: true, standalone: true) { "Archived report" }
      def action = render_component(standalone: true) { "Copy invite link" }
    end
  end
end
