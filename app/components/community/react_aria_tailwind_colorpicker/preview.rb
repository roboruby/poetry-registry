# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorpicker
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Fill color", value: "#7f007f")
      def without_label = render_component(value: "#0ea5e9")
    end
  end
end
