# frozen_string_literal: true

module Community
  module PhoneMockup
    # A modern phone's frame, drawn as one SVG at the phone's proportions,
    # around a screenshot or a muted looping video clipped to the screen's
    # rounded corners. Decorative: the frame is hidden from assistive
    # technology, and the image's description belongs in the caption or
    # alt text around it.
    #
    # Adapted from Magic UI's iphone (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui, renamed for the generic
    # device it draws.
    #
    # @example A screenshot in a hero
    #   <%= community_phone_mockup(src: image_path("app/home.png"), class: "w-72") %>
    class Component < Poetry::Core::Component
      helper :community_phone_mockup

      AGENT_RULES = [
        "src: is a screenshot at the phone's portrait proportions; video_src: a short muted loop. Give one, or neither for a blank screen.",
        "The mockup is decoration: describe what the screen shows in nearby text when it matters."
      ].freeze

      option :src, :string, doc: "The screenshot shown on the screen."
      option :video_src, :string, doc: "A muted looping video shown on the screen, in place of src:."

      part "phone-mockup", "The root at the phone's aspect ratio"
      part "phone-mockup-screen", "The rounded screen area holding the image or video"

      private

      def media? = src.present? || video_src.present?

      # Each instance masks its own screen, so several phones share a page.
      def mask_id = "phone-mockup-screen-#{object_id.to_s(36)}"

      def mask_url = media? ? "url(##{mask_id})" : "none"
    end
  end
end
