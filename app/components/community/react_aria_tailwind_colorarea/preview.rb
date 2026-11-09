# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorarea
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: "hsb(219, 58%, 93%)")
      def lightness = render_component(value: "hsl(219, 79%, 66%)", color_space: :hsl)
      def disabled = render_component(value: "hsb(219, 58%, 93%)", disabled: true)
    end
  end
end
