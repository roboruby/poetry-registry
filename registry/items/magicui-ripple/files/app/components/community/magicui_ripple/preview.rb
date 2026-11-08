# frozen_string_literal: true

module Community
  module MagicuiRipple
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def small = render_component(size: 120, count: 4, duration: "3s")
    end
  end
end
