# frozen_string_literal: true

module Community
  module MagicuiInteractiveGridPattern
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(squares: [ 12, 6 ])
    end
  end
end
