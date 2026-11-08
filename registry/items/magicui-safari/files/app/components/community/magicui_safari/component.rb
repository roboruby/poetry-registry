# frozen_string_literal: true

module Community
  module MagicuiSafari
    # A Safari window drawn as one SVG at the browser's proportions, with an
    # address bar showing a URL, around a screenshot or a muted looping video
    # clipped to the page area. Decorative: the frame is hidden from assistive
    # technology, and the screen's description belongs in nearby text.
    #
    # Adapted from Magic UI's safari (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A screenshot in a hero
    #   <%= magicui_safari(url: "example.com", src: image_path("app/home.png")) %>
    class Component < Poetry::Core::Component
      helper :magicui_safari

      AGENT_RULES = [
        "src: is a screenshot at the window's 1200 x 700 proportions; video_src: a short muted loop. Give one, or neither for a blank page.",
        "mode: :simple drops the toolbar buttons and keeps only the address bar. The mockup is decoration: describe the screen in nearby text."
      ].freeze

      option :url, :string, doc: "The address shown in the address bar."
      option :src, :string, doc: "The screenshot shown in the page area."
      option :video_src, :string, doc: "A muted looping video shown in the page area, in place of src:."
      option :mode, :string, default: "default", doc: "default shows the toolbar buttons, simple only the address bar."

      part "magicui-safari", "The root at the browser's aspect ratio"
      part "magicui-safari-screen", "The page area holding the image or video"

      private

      def media? = src.present? || video_src.present?

      def image_src = src

      def default_mode? = mode.to_s == "default"

      # Each instance masks its own page area, so several windows share a page.
      def mask_id = @mask_id ||= "#{poetry_instance_id("magicui-safari")}-screen"

      def mask_url = media? ? "url(##{mask_id})" : "none"
    end
  end
end
