# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorthumb
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(color: "hsl(0 100% 50%)")
      def focused = render_component(color: "#7c3aed", data: { focus_visible: true })
      def disabled = render_component(color: "#7c3aed", disabled: true)
    end
  end
end
