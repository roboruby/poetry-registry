# frozen_string_literal: true

module Community
  module MagicuiWarpBackground
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Warp Background" }
      def dense = render_component(beams_per_side: 5, beam_size: 4, seed: 7) { "More beams" }
    end
  end
end
