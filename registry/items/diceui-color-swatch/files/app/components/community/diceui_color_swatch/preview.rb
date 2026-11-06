# frozen_string_literal: true

module Community
  module DiceuiColorSwatch
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(color: "oklch(0.62 0.19 260)")
      def translucent = render_component(color: "rgb(220 38 38 / 0.4)", size: :lg)
      def none = render_component
      def disabled = render_component(color: "#16a34a", disabled: true)
    end
  end
end
