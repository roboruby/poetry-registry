# frozen_string_literal: true

module Community
  module CultUiGatewaySvgIllustration
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def sized = render_component(width: 330, height: 150)
      def without_grid = render_component(show_background_grid: false)
    end
  end
end
