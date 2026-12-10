# frozen_string_literal: true

module Community
  module CultUiEdgeBlur
    class Preview < Poetry::Core::Preview::Base
      def bottom = render_component(position: "bottom")
      def top = render_component(position: "top", height: 96)
    end
  end
end
