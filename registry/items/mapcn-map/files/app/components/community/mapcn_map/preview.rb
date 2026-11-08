# frozen_string_literal: true

module Community
  module MapcnMap
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(center: [ -74.006, 40.7128 ], zoom: 11, class: "h-[420px]")
      end

      def globe
        render_component(blank: true, projection: :globe, zoom: 1.5, class: "h-[420px]")
      end
    end
  end
end
