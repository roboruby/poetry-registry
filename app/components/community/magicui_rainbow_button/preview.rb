# frozen_string_literal: true

module Community
  module MagicuiRainbowButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Get Unlimited Access" }
      def outline = render_component(variant: :outline) { "Get Unlimited Access" }
      def large_link = render_component(size: :lg, href: "/pricing") { "See pricing" }
    end
  end
end
