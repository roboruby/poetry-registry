# frozen_string_literal: true

module Community
  module CultUiYoutubeVideoPlayer
    # A YouTube video on a card: its thumbnail, a round play button and its
    # title, with a button in the corner that maximizes it. Play swaps the
    # thumbnail for YouTube's player. Maximize lifts the same card over a
    # blurred backdrop and moves it to the middle of the window, 90% of its
    # width and at most 1200 px wide, while the page keeps its space; the
    # video plays on through the move. Minimize, Escape or a click on the
    # backdrop moves it back. The corner button hides while the video
    # plays, and shows on hover, on keyboard focus and while maximized.
    #
    # Adapted from cult-ui's youtube-video-player (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original renders a second copy of the card for the maximized state;
    # here one card is lifted into the top layer, so one player keeps
    # playing.
    #
    # @example A video from its address, with a title
    #   <%= cult_ui_youtube_video_player(video_id: "https://youtu.be/dQw4w9WgXcQ",
    #                                    title: "Using Short YouTube URL") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_youtube_video_player

      CONTROLLER = :"community--cult-ui-youtube-video-player"
      # YouTube's player options, as the original sets them.
      EMBED_OPTIONS = "autoplay=1&rel=0&modestbranding=1&iv_load_policy=3&showinfo=0&controls=1"

      AGENT_RULES = [
        "video_id: is a YouTube video's id, its watch address (youtube.com/watch?v=<id>) or its short " \
        "address (youtu.be/<id>).",
        "thumbnail_src: replaces YouTube's thumbnail; the image is the host's own.",
        "Each *_class: option merges classes onto one part; class: sizes the root."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :start_expanded, from: :default_expanded, if: :default_expanded
            value :card_inline, from: :card_classes
            value :card_expanded, from: :expanded_card_classes
            value :title_inline, from: :title_classes, if: :title?
            value :title_expanded, from: :expanded_title_classes, if: :title?
            value :maximize_label
            value :minimize_label
            action :hold_morph, on: :"turbo:before-morph-element"
          end
        end
        on :card do
          controller(CONTROLLER) { target :card }
        end
        on :player do
          controller(CONTROLLER) { target :player }
        end
        on :title do
          controller(CONTROLLER) { target :title }
        end
        on :template do
          controller(CONTROLLER) { target :frame }
        end
        on :play do
          controller(CONTROLLER) { action :play, on: :click }
        end
        on :expand do
          controller CONTROLLER do
            target :expand
            action :toggle, on: :click
          end
        end
        on :backdrop do
          controller CONTROLLER do
            target :backdrop
            action :minimize, on: :click
          end
        end
      end

      option :video_id, :string, required: true,
                                 doc: "The video's id, its watch address (youtube.com/watch?v=<id>) or its short address (youtu.be/<id>)."
      option :title, :string, doc: "Shown under the play button; the thumbnail's alt text and the player's title."
      option :default_expanded, :boolean, default: false, doc: "Opens maximized once the page has loaded."
      option :thumbnail_src, :string, doc: "An image in place of YouTube's thumbnail."
      option :container_class, :string, doc: "Classes merged onto the card in the page."
      option :expanded_class, :string, doc: "Classes merged onto the card while maximized."
      option :player_class, :string, doc: "Classes merged onto the 16:9 box that holds the thumbnail and the player."
      option :thumbnail_class, :string, doc: "Classes merged onto the box behind the thumbnail."
      option :thumbnail_image_class, :string, doc: "Classes merged onto the thumbnail image."
      option :play_button_class, :string, doc: "Classes merged onto the play button."
      option :play_icon_class, :string, doc: "Classes merged onto the play icon."
      option :title_class, :string, doc: "Classes merged onto the title."
      option :controls_class, :string, doc: "Classes merged onto the corner that holds the maximize button."
      option :expand_button_class, :string, doc: "Classes merged onto the maximize button."
      option :backdrop_class, :string, doc: "Classes merged onto the backdrop behind the maximized card."

      part "cult-ui-youtube-video-player", "The root, holding the card's space in the page; data-playing once the video " \
                                           "plays, data-expanded while maximized, data-lifted while the card is out of the page"
      part "cult-ui-youtube-video-player-card", "The card, a manual popover the controller lifts into the top layer"
      part "cult-ui-youtube-video-player-player", "The 16:9 box holding the thumbnail, the overlay and the player"
      part "cult-ui-youtube-video-player-thumbnail", "The box behind the thumbnail"
      part "cult-ui-youtube-video-player-image", "The thumbnail image"
      part "cult-ui-youtube-video-player-overlay", "The play button and the title"
      part "cult-ui-youtube-video-player-title", "The title under the play button"
      part "cult-ui-youtube-video-player-template", "The YouTube player, held until Play"
      part "cult-ui-youtube-video-player-controls", "The corner holding the maximize button"
      part "cult-ui-youtube-video-player-press", "The maximize button's wrapper, scaled on hover and press"
      part "cult-ui-youtube-video-player-turn", "The maximize button's icons, a half turn while maximized"
      part "cult-ui-youtube-video-player-backdrop", "The blurred backdrop behind the maximized card; a click minimizes"

      # The video's id, read from a watch or short address as the original
      # reads it; anything else is taken as the id itself.
      #
      # @return [String]
      def video_key
        @video_key ||= begin
          given = video_id.to_s.strip
          address = URI.parse(given) if given.include?("youtube.com") || given.include?("youtu.be")
          if address.nil? || !address.absolute?
            given
          elsif given.include?("youtube.com")
            URI.decode_www_form(address.query.to_s).assoc("v")&.last || ""
          else
            address.path.to_s.delete_prefix("/")
          end
        rescue URI::InvalidURIError, ArgumentError
          given
        end
      end

      # The thumbnail: thumbnail_src:, or YouTube's for the video.
      #
      # @return [String, nil]
      def thumbnail_url
        return thumbnail_src if thumbnail_src.present?

        "https://i.ytimg.com/vi/#{ERB::Util.url_encode(video_key)}/hqdefault.jpg" if video_key.present?
      end

      # YouTube's player for the video, with the original's options.
      #
      # @return [String]
      def embed_url
        "https://www.youtube.com/embed/#{ERB::Util.url_encode(video_key)}?#{EMBED_OPTIONS}"
      end

      private

      def title? = title.present?

      def phrase(key, default) = t("community.cult_ui_youtube_video_player.#{key}", default: default)
      def play_label = phrase(:play, "Play video")
      def maximize_label = phrase(:maximize, "Maximize video")
      def minimize_label = phrase(:minimize, "Minimize video")

      def card_classes = css(:card, class: container_class)
      def expanded_card_classes = css(:expanded_card, class: expanded_class)
      def title_classes = css(:title, class: title_class)
      def expanded_title_classes = css(:expanded_title, class: title_class)

      def card_attributes
        element_attributes(:card, { "class" => card_classes, "popover" => "manual" })
      end

      def image_attributes
        element_attributes(:image, { "src" => thumbnail_url, "alt" => title.presence || phrase(:thumbnail, "Video thumbnail"),
                                     "class" => css(:image, class: thumbnail_image_class) })
      end

      def frame_attributes
        { "data-slot" => "cult-ui-youtube-video-player-frame", "class" => css(:frame), "src" => embed_url,
          "title" => title.presence || phrase(:video, "YouTube video player"), "allowfullscreen" => true,
          "allow" => "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" }
      end

      def backdrop_attributes
        element_attributes(:backdrop, { "type" => "button", "popover" => "manual", "tabindex" => "-1",
                                        "aria-label" => phrase(:close, "Close expanded video"),
                                        "class" => css(:backdrop, class: backdrop_class) })
      end

      def play_button
        render(Poetry::Ui::Button::Component.new(variant: :secondary, size: :"icon-lg", label: play_label,
                                                 class: css(:play, class: play_button_class), **stimulus_attributes_for(:play))) do
          render Poetry::Ui::Icon::Component.new(name: :play, class: css(:play_icon, class: play_icon_class))
        end
      end

      def expand_button
        render(Poetry::Ui::Button::Component.new(variant: :secondary, size: :icon, label: maximize_label,
                                                 class: css(:expand, class: expand_button_class), **stimulus_attributes_for(:expand))) do
          element_tag(:span, **element_attributes(:turn)) do
            safe_join([ render(Poetry::Ui::Icon::Component.new(name: :"maximize-2", class: css(:maximize_icon))),
                       render(Poetry::Ui::Icon::Component.new(name: :"minimize-2", class: css(:minimize_icon))) ])
          end
        end
      end
    end
  end
end
