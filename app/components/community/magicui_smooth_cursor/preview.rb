# frozen_string_literal: true

module Community
  module MagicuiSmoothCursor
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def dot = render_component { helpers.tag.span(class: "block size-4 rounded-full bg-chart-1") }
    end
  end
end
