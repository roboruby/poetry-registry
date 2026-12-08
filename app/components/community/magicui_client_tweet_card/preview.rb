# frozen_string_literal: true

module Community
  module MagicuiClientTweetCard
    class Preview < Poetry::Core::Preview::Base
      # The video's poster stands in as a photo: X's video host refuses browsers.
      def default = render_component(id: "1668408059125702661", play_video: false)

      def x_logo = render_component(id: "1668408059125702661", play_video: false, logo: "x")

      # A tweet the cache lacks shows the loading skeleton and loads in a frame.
      def lazy = render_component(id: "1668408059125702661", play_video: false, lazy: true)

      def not_found = render_component(id: "1668408059125702660")

      def with_fallback
        render_component(id: "1668408059125702660") { "This tweet is no longer available." }
      end
    end
  end
end
