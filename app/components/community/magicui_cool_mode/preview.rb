# frozen_string_literal: true

module Community
  module MagicuiCoolMode
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Press and hold" }
      def emoji = render_component(particle: "🔥", size: 20) { "Burn" }
    end
  end
end
