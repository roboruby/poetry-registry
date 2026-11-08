# frozen_string_literal: true

module Community
  module MagicuiInteractiveHoverButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Hover me" }
      def link = render_component(href: "/pricing") { "See pricing" }
    end
  end
end
