# frozen_string_literal: true

module Community
  module MagicuiGlyphMatrix
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "h-64")
      end
    end
  end
end
