# frozen_string_literal: true

module Community
  module MagicuiAnimatedShinyText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Introducing Poetry" }
      def wide = render_component(shimmer_width: 200) { "A wider glare" }
    end
  end
end
