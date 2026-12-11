# frozen_string_literal: true

module Community
  module CultUiIllustrationGraph
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def sized = render_component(width: 360, height: 148)
      def without_highlight = render_component(show_highlight_area: false)

      def other_words
        render_component(badge_text: "p95", header_text: "checkout / latency", y_axis_labels: [ "2s", "1s", "0s" ],
                         x_axis_labels: [ "24h ago", "now" ], footer_text: "Investigate 24h ago / now")
      end
    end
  end
end
