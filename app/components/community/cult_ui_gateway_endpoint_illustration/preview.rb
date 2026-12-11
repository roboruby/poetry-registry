# frozen_string_literal: true

module Community
  module CultUiGatewayEndpointIllustration
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def sized = render_component(width: 330, height: 150)
      def without_rings = render_component(show_radial_circles: false)
    end
  end
end
