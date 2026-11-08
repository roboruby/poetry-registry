# frozen_string_literal: true

module Community
  module MagicuiHeroVideoDialog
    # A video thumbnail with a frosted play button that opens the video in
    # a modal. Hovering or focusing the thumbnail dims it and grows the
    # play button; pressing it opens a native modal <dialog> over a dark,
    # blurred backdrop, where the video player (an embed iframe) springs in
    # with one of eight entrance styles. Escape, the close button or a
    # click anywhere outside the player closes it, and the player is
    # unloaded on close so the video stops. The server renders the
    # thumbnail; the controller only opens and closes the modal, and
    # reduced motion opens and closes at once.
    #
    # Adapted from magicui/hero-video-dialog (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The React version mounts
    # the overlay with AnimatePresence and motion variants; here the
    # variants are CSS keyframes keyed on the dialog's data-open and
    # data-closed pair, and the iframe gets its src only while open.
    #
    # @example A product hero
    #   <%= magicui_hero_video_dialog(video_src: "https://www.youtube.com/embed/qh3NGpYRG3I",
    #                                 thumbnail_src: image_url("hero.png"),
    #                                 thumbnail_alt: "Product tour") %>
    class Component < Poetry::Core::Component
      helper :magicui_hero_video_dialog

      CONTROLLER = :"community--magicui-hero-video-dialog"
      ANIMATIONS = %i[from_bottom from_center from_top from_left from_right fade
                      top_in_bottom_out left_in_right_out].freeze
      URL = %r{\Ahttps?://}i

      AGENT_RULES = [
        "video_src: is an embed URL (a YouTube or Vimeo /embed/ address), http or https only.",
        "thumbnail_src: is the still the visitor presses; thumbnail_alt: describes it.",
        "animation_style: picks the entrance: #{ANIMATIONS.join(", ")}."
      ].freeze

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
        on :trigger do
          controller CONTROLLER do
            target :trigger
            action :open, on: :click
          end
        end
        on :content do
          controller CONTROLLER do
            target :content
            action :close, on: :cancel
            action :close, on: :click
            action :closed, on: :close
          end
        end
        on :video do
          controller(CONTROLLER) { target :video }
        end
      end

      option :video_src, :string, required: true, doc: "The embed URL the player loads when the dialog opens."
      option :thumbnail_src, :string, required: true, doc: "The thumbnail image's URL."
      option :thumbnail_alt, :string, default: "Video thumbnail", doc: "The thumbnail's alt text."
      option :animation_style, :symbol, default: :from_center,
                                        doc: "How the player enters and leaves: #{ANIMATIONS.join(", ")}."
      option :video_title, :string, default: "Hero Video player",
                                    doc: "The player's title, also the dialog's accessible name."

      validates :animation_style, inclusion: { in: ANIMATIONS }
      validates :video_src, format: { with: URL }

      part "magicui-hero-video-dialog", "The root around the thumbnail button and the dialog"
      part "magicui-hero-video-dialog-trigger", "The thumbnail button that opens the dialog (aria-expanded follows it)"
      part "magicui-hero-video-dialog-thumbnail", "The thumbnail image, dimmed on hover and focus"
      part "magicui-hero-video-dialog-play", "The frosted halo and gradient disc holding the play icon"
      part "magicui-hero-video-dialog-content", "The modal <dialog>: the full-screen dark, blurred backdrop",
           states: { "data-open" => "open", "data-closed" => "closed or fading out (the server-rendered state)" }
      part "magicui-hero-video-dialog-panel", "The 16:9 box that springs in with the animation style",
           states: { "data-animation" => "the entrance style, dashed (from-center)" }
      part "magicui-hero-video-dialog-close", "The round close button above the player's top right corner"
      part "magicui-hero-video-dialog-frame", "The white-bordered, rounded frame around the player"
      part "magicui-hero-video-dialog-video", "The player iframe; its src is set while open and removed on close"

      private

      def content_id
        @content_id ||= "#{poetry_instance_id("magicui-hero-video-dialog")}-content"
      end

      def label(key, default) = t("community.magicui_hero_video_dialog.#{key}", default: default)

      def trigger_attributes
        element_attributes(:trigger, { "type" => "button", "aria-label" => label(:play, "Play video"),
                                       "aria-haspopup" => "dialog", "aria-expanded" => "false",
                                       "aria-controls" => content_id })
      end

      def thumbnail_attributes
        element_attributes(:thumbnail, { "src" => thumbnail_src, "alt" => thumbnail_alt,
                                         "width" => 1920, "height" => 1080 })
      end

      def content_attributes
        element_attributes(:content, { "id" => content_id, "aria-label" => video_title, "data-closed" => "" })
      end

      def panel_attributes
        element_attributes(:panel, { "data-animation" => animation_style.to_s.tr("_", "-") })
      end

      def close_attributes
        element_attributes(:close, { "type" => "button", "aria-label" => label(:close, "Close video") })
      end

      def video_attributes
        element_attributes(:video, {
          "title" => video_title, "data-src" => video_src, "allowfullscreen" => true,
          "allow" => "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
        })
      end
    end
  end
end
