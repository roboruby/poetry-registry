# frozen_string_literal: true

module Community
  module ReactAriaCssColorswatchpicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(colors: %w[#7c3aed #10b981 #f97316 #ef4444], value: "#10b981", name: "preview", label: "Colour")
      end
    end
  end
end
