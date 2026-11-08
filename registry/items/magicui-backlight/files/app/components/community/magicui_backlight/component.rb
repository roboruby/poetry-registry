# frozen_string_literal: true

module Community
  module MagicuiBacklight
    # A backlight glow behind a video, image or SVG: the wrapped content is
    # blurred, saturated and laid under its sharp self by an SVG filter.
    # Pure server markup, no script.
    #
    # Adapted from Magic UI's backlight (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Behind an image
    #   <%= magicui_backlight(blur: 30) { image_tag(src, class: "rounded-xl") } %>
    class Component < Poetry::Core::Component
      helper :magicui_backlight

      AGENT_RULES = [
        "Wrap one media element (img, video, svg); blur: is the glow's spread in pixels."
      ].freeze

      option :blur, :integer, default: 20, doc: "The glow's blur radius (stdDeviation), in pixels."

      part "magicui-backlight", "The root wrapping the filter and the content"
      part "magicui-backlight-content", "The box the glow filter applies to"

      private

      def filter_id = @filter_id ||= poetry_instance_id("magicui-backlight")

      def filter_url = "url(##{filter_id})"
    end
  end
end
