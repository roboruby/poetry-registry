# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorswatchpicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(colors: %w[#A00 #f80 #080 #08f #088 #008], value: "#A00", name: "preview", label: "Colour")
      end
    end
  end
end
