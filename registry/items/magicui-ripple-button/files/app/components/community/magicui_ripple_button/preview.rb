# frozen_string_literal: true

module Community
  module MagicuiRippleButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Click me" }
      def coloured = render_component(ripple_color: "var(--chart-2)", duration: 900) { "Subscribe" }
    end
  end
end
