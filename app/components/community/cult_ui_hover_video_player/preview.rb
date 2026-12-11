# frozen_string_literal: true

module Community
  module CultUiHoverVideoPlayer
    class Preview < Poetry::Core::Preview::Base
      SAMPLE = "https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4"
      THUMBNAIL = "https://www.cult-ui.com/placeholders/newcopy-thumbnail.png"

      def default
        render_component(video_src: SAMPLE, thumbnail_src: THUMBNAIL)
      end

      def with_controls
        render_component(video_src: SAMPLE, thumbnail_src: THUMBNAIL, muted: true, enable_controls: true)
      end

      def cropped
        render_component(video_src: SAMPLE, crop_top: 10, crop_bottom: 10, restart_on_paused: true, playback_range_start: 1)
      end
    end
  end
end
