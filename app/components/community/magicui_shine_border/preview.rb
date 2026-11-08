# frozen_string_literal: true

module Community
  module MagicuiShineBorder
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def gradient = render_component(shine_color: [ "#A07CFE", "#FE8FB5", "#FFBE7B" ], border_width: 2, duration: 8)
    end
  end
end
