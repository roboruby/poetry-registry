# frozen_string_literal: true

module Community
  module MagicuiAnimatedGradientText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Introducing Poetry" }
      def fast = render_component(speed: 2, color_from: "#ffaa40", color_to: "#9c40ff") { "Ship faster" }
    end
  end
end
