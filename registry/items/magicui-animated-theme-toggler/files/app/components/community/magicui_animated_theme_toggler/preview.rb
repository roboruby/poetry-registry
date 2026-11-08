# frozen_string_literal: true

module Community
  module MagicuiAnimatedThemeToggler
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def star_from_center
        render_component(shape: :star, from_center: true, duration: 700)
      end
    end
  end
end
