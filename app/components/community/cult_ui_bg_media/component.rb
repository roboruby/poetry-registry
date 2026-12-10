# frozen_string_literal: true

module Community
  module CultUiBgMedia
    # A full-width background box holding an image or a muted
    # video that covers it, with an optional light or dark veil over the
    # media. A video box has a Pause/Play button at its bottom right: the
    # button and its label follow the video's real state, and under reduced
    # motion the video starts paused with the button reading Play. The box
    # is the screen's height (500 to 1000 px, at least 600 px from the lg
    # breakpoint) unless class: gives it another.
    #
    # Adapted from cult-ui's bg-media (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A video hero with a light veil
    #   <%= cult_ui_bg_media(type: :video, src: "https://example.com/loop.mp4", variant: :light) %>
    # @example A picture with a dark veil in a fixed height
    #   <%= cult_ui_bg_media(src: image_path("hero.jpg"), alt: "A harbour at dawn", variant: :dark, class: "h-[480px] max-h-none min-h-0") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_bg_media

      TYPES = %i[image video].freeze
      VARIANTS = %i[none light dark].freeze

      AGENT_RULES = [
        "The box takes no children: it is the media and, for a video, its Pause/Play button. Give it a height with class: " \
        "(h-[480px] max-h-none min-h-0) when the screen's height is not wanted.",
        "variant: is the veil over the media (none, light, dark; white or black at 30%). An image needs alt: unless it is decoration.",
        "A video is muted and plays inline; it starts paused under reduced motion. src: is a video URL that serves MP4."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-bg-media" do
            register
          end
        end
        on :video do
          controller :"community--cult-ui-bg-media" do
            target :video
            action :sync, on: :play
            action :sync, on: :pause
          end
        end
        on :toggle do
          controller :"community--cult-ui-bg-media" do
            target :toggle
            action :toggle, on: :click
          end
        end
      end

      option :src, :string, required: true, doc: "The image or video URL."
      option :type, :symbol, default: :image, doc: "image or video."
      option :variant, :symbol, default: :light, doc: "The veil over the media: none, light (white at 30%) or dark (black at 30%)."
      option :alt, :string, default: "", doc: "The image's description; a video is hidden from assistive technology."

      validates :type, inclusion: { in: TYPES }
      validates :variant, inclusion: { in: VARIANTS }

      part "cult-ui-bg-media", "The positioned box that clips its media"
      part "cult-ui-bg-media-image", "The image, covering the box, its bottom right corner rounded"
      part "cult-ui-bg-media-video", "The muted video covering the box"
      part "cult-ui-bg-media-veil", "The light or dark layer over the media"
      part "cult-ui-bg-media-toggle", "The Pause/Play button at the box's bottom right"

      private

      def video? = type == :video

      # The button's four strings, translated; the controller swaps between them.
      def words
        @words ||= {
          pause: t("community.cult_ui_bg_media.pause", default: "Pause"),
          play: t("community.cult_ui_bg_media.play", default: "Play"),
          pause_video: t("community.cult_ui_bg_media.pause_video", default: "Pause video"),
          play_video: t("community.cult_ui_bg_media.play_video", default: "Play video")
        }
      end
      def veil_class = css(variant == :light ? :veil_light : :veil_dark)
      def veil? = variant != :none
    end
  end
end
