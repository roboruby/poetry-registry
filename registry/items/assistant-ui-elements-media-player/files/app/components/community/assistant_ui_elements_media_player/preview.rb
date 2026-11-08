# frozen_string_literal: true

module Community
  module AssistantUiElementsMediaPlayer
    class Preview < Poetry::Core::Preview::Base
      AUDIO = "https://interactive-examples.mdn.mozilla.net/media/cc0-audio/t-rex-roar.mp3"
      VIDEO = "https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4"

      def default
        render_component(src: AUDIO, title: "T-rex roar", duration_ms: 3_000)
      end

      def video
        render_component(media: :video, src: VIDEO, title: "A flower opening")
      end
    end
  end
end
