# frozen_string_literal: true

module Community
  module CultUiTextureOverlay
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(texture: :dots)
      end

      def grid
        render_component(texture: :grid, opacity: 0.6)
      end
    end
  end
end
