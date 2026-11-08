# frozen_string_literal: true

module Community
  module MagicuiFloating3dParticles
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(quantity: 300, class: "h-64")
      end
    end
  end
end
