# frozen_string_literal: true

module Community
  module ToolUiVideo
    class Preview < Poetry::Core::Preview::Base
      SAMPLE = "https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4"

      def default
        render_component(src: SAMPLE, title: "A flower opening", href: "https://developer.mozilla.org",
          description: "A short public-domain clip.", source: "MDN", duration_ms: 5_000, created_at: "2026-10-01T12:00:00Z", autoplay: false)
      end
    end
  end
end
