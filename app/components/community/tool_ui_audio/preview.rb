# frozen_string_literal: true

module Community
  module ToolUiAudio
    class Preview < Poetry::Core::Preview::Base
      SAMPLE = "https://interactive-examples.mdn.mozilla.net/media/cc0-audio/t-rex-roar.mp3"

      def default
        render_component(src: SAMPLE, title: "T-Rex roar", description: "A short public-domain sound.", duration_ms: 4_000)
      end

      def compact
        render_component(src: SAMPLE, title: "T-Rex roar", description: "A short public-domain sound.", duration_ms: 4_000, variant: :compact)
      end
    end
  end
end
