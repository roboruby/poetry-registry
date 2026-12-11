# frozen_string_literal: true

module Community
  module CultUiGatewayRouteIllustration
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def sized = render_component(width: 330, height: 150)
      def without_gradient_ring = render_component(show_gradient_ring: false)
    end
  end
end
