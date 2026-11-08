# frozen_string_literal: true

module Community
  module MagicuiParticles
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(quantity: 100, ease: 80, class: "relative h-64")
      end
    end
  end
end
