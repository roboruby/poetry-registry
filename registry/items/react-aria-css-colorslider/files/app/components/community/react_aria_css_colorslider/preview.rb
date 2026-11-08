# frozen_string_literal: true

module Community
  module ReactAriaCssColorslider
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: "hsl(0, 100%, 50%)", channel: :hue)
      def alpha = render_component(value: "#f00", channel: :alpha, label: "Red opacity")
      def vertical = render_component(value: "hsl(219, 79%, 66%)", channel: :hue, orientation: :vertical)
      def disabled = render_component(value: "hsl(219, 79%, 66%)", channel: :saturation, disabled: true)
    end
  end
end
