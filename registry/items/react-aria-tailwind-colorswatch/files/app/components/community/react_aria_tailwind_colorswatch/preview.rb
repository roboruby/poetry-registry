# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorswatch
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(color: "rgb(124 58 237 / 0.5)", label: "Violet, half transparent")
      end
    end
  end
end
