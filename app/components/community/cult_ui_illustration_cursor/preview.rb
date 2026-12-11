# frozen_string_literal: true

module Community
  module CultUiIllustrationCursor
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(name: "Jane", color: "#059669", side: :right, class: "left-1/2 top-1/2")
      end
    end
  end
end
