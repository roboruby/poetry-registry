# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorwheel
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(hue: 30)
      def disabled = render_component(hue: 200, disabled: true)
    end
  end
end
