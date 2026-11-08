# frozen_string_literal: true

module Community
  module MagicuiProgressiveBlur
    class Preview < Poetry::Core::Preview::Base
      def bottom = render_component(position: "bottom")
      def top = render_component(position: "top", height: "25%")
    end
  end
end
