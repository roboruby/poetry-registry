# frozen_string_literal: true

module Community
  module MagicuiAndroid
    # An Android phone's frame, drawn as one SVG at the phone's proportions
    # with side buttons and a punch-hole camera, around a screenshot or a
    # muted looping video clipped to the screen's rounded corners.
    # Decorative: the frame is hidden from assistive technology, and the
    # image's description belongs in the caption or alt text around it.
    #
    # Adapted from Magic UI's android (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A screenshot in a hero
    #   <%= magicui_android(src: image_path("app/home.png"), class: "w-72") %>
    class Component < Poetry::Core::Component
      helper :magicui_android

      AGENT_RULES = [
        "src: is a screenshot at the phone's portrait proportions; video_src: a short muted loop. Give one, or neither for a blank screen.",
        "The mockup is decoration: describe what the screen shows in nearby text when it matters."
      ].freeze

      option :src, :string, doc: "The screenshot shown on the screen."
      option :video_src, :string, doc: "A muted looping video shown on the screen, in place of src:."

      part "magicui-android", "The root at the phone's aspect ratio"
      part "magicui-android-screen", "The rounded screen area holding the image or video"

      private

      def media? = src.present? || video_src.present?

      # Each instance masks its own screen, so several phones share a page;
      # the id is the instance's, stable across a Turbo morph. Asked for
      # once: poetry_instance_id answers a new id each time, and the mask
      # and what names it must agree.
      def mask_id = @mask_id ||= "#{poetry_instance_id("magicui-android")}-screen"

      def mask_url = media? ? "url(##{mask_id})" : "none"
    end
  end
end
