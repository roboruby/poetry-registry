# frozen_string_literal: true

module Community
  module CultUiIllustrationCardGrid
    class Preview < Poetry::Core::Preview::Base
      def default = render_component

      def two_cards
        render_component do |grid|
          grid.with_item(title: "One API key, hundreds of models", description: "Unified billing across your stack.") do
            helpers.cult_ui_gateway_endpoint_illustration
          end
          grid.with_item(title: "No markup, just list price", description: "Pay exactly what providers charge.") do
            helpers.cult_ui_gateway_route_illustration
          end
        end
      end
    end
  end
end
