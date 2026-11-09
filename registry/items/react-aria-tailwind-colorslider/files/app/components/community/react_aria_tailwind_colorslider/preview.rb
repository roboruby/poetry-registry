# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorslider
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: "hsl(0, 100%, 50%)", channel: :hue, label: "Hue")
      def alpha = render_component(value: "#f00", channel: :alpha, label: "Opacity")
      def vertical = render_component(value: "hsl(0, 100%, 50%)", channel: :hue, label: "Hue", orientation: :vertical)
      def disabled = render_component(value: "hsl(219, 79%, 66%)", channel: :saturation, label: "Saturation", disabled: true)
    end
  end
end
