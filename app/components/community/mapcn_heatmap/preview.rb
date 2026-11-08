# frozen_string_literal: true

module Community
  module MapcnHeatmap
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "h-[480px]")
      end

      def original_ramp
        render_component(colors: %w[#fff7bc #fee391 #fec44f #fe9929 #d7301f], class: "h-[480px]")
      end
    end
  end
end
