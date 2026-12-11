# frozen_string_literal: true

module Community
  module CultUiSpeechBubble
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component { "Hello, how are you?" }
      end

      def without_cursor
        render_component(show_cursor: false) { "No cursor variant" }
      end
    end
  end
end
