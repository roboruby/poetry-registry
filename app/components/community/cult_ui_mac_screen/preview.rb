# frozen_string_literal: true

module Community
  module CultUiMacScreen
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          frame_src: "https://www.cult-ui.com/component-frames/apple-computer-img.png",
          src: "https://media.giphy.com/media/sIIhZliB2McAo/giphy.gif"
        )
      end
    end
  end
end
