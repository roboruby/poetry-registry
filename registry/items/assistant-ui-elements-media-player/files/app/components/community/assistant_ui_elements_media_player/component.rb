# frozen_string_literal: true

module Community
  module AssistantUiElementsMediaPlayer
    # An audio or video player. Audio is a bordered row with an ink
    # play/pause button, a title over a seek range and an "m:ss / m:ss"
    # label; video is the native player in a tinted frame with the title and
    # length beneath. The controller plays and seeks the audio, fills the
    # length from the file's metadata, and shows "Can't play this audio"
    # when the file fails.
    #
    # Nothing is fetched from another host until the reader presses play,
    # since a media address a model or a tool supplied tells its host the
    # chat was viewed: such a source is held back (the audio has no length
    # but duration_ms:, the video is an empty frame under a play button),
    # and its artwork or poster is not drawn. media_origins: lists the
    # origins the player may load from at once; a path on the page's host,
    # a blob: URL and a data: image, audio or video always load.
    #
    # Adapted from assistant-ui's elements-media-player (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example An audio clip with a known length
    #   <%= assistant_ui_elements_media_player(src: clip.url, title: clip.title, duration_ms: clip.duration_ms) %>
    # @example A video
    #   <%= assistant_ui_elements_media_player(media: :video, src: clip.url, title: clip.title, ratio: "4:3") %>
    # @example Media on the app's own bucket, loaded at once
    #   <%= assistant_ui_elements_media_player(src: clip.url, title: clip.title, media_origins: ["https://media.example.com"]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_media_player

      HREF = Community::AssistantUiElementsHrefHelper
      MEDIA = %i[audio video].freeze
      RATIOS = { "16:9" => "aspect-video", "4:3" => "aspect-[4/3]", "1:1" => "aspect-square", "9:16" => "aspect-[9/16]", "auto" => nil }.freeze

      AGENT_RULES = [
        "media: is :audio (default) or :video. src: is the file; title: names it. duration_ms: shows a length until the file's metadata loads.",
        "artwork: is audio only, poster: and ratio: are video only.",
        "A src:, artwork: or poster: on another host is not fetched until play is pressed unless media_origins: lists its origin " \
        "([\"https://media.example.com\"]; [\"*\"] lists every one). A path on the page's host, blob: and data: media always load."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-media-player" do
            register
            value :duration_ms, if: -> { duration_ms }
            value :play_label
            value :pause_label
            value :src, if: :held?
          end
        end
        on :start do
          controller(:"community--assistant-ui-elements-media-player") do
            target :start
            action :start, on: :click
          end
        end
        %i[audio video].each do |name|
          on name do
            controller(:"community--assistant-ui-elements-media-player") do
              target :media
              action :loaded, on: :loadedmetadata
              action :tick, on: :timeupdate
              action :played, on: :play
              action :paused, on: :pause
              action :errored, on: :error
            end
          end
        end
        on :toggle do
          controller(:"community--assistant-ui-elements-media-player") do
            target :toggle
            action :toggle, on: :click
          end
        end
        on :play_icon do
          controller(:"community--assistant-ui-elements-media-player") { target :play_icon }
        end
        on :pause_icon do
          controller(:"community--assistant-ui-elements-media-player") { target :pause_icon }
        end
        on :seek do
          controller :"community--assistant-ui-elements-media-player" do
            target :seek
            action :seek, on: :input
          end
        end
        on :time do
          controller(:"community--assistant-ui-elements-media-player") { target :time }
        end
        on :length do
          controller(:"community--assistant-ui-elements-media-player") { target :length }
        end
        on :meta do
          controller(:"community--assistant-ui-elements-media-player") { target :meta }
        end
        on :error do
          controller(:"community--assistant-ui-elements-media-player") { target :error }
        end
      end

      option :media, :symbol, default: :audio, doc: "audio or video."
      option :src, :string, required: true, doc: "The media file."
      option :title, :string, doc: "The player's name, shown and used in the button's label."
      option :artwork, :string, doc: "Audio: a square picture before the button."
      option :poster, :string, doc: "Video: the still shown before it plays."
      option :ratio, :string, default: "16:9", doc: "Video: 16:9, 4:3, 1:1, 9:16 or auto."
      option :duration_ms, :integer, doc: "The length in milliseconds, shown until the file's metadata loads."
      option :media_origins, ActiveModel::Type::Value.new,
             doc: "Origins the player may fetch from before play is pressed, such as [\"https://media.example.com\"]; [\"*\"] is every one."

      validates :media, inclusion: { in: MEDIA }
      validates :ratio, inclusion: { in: RATIOS.keys }

      part "assistant-ui-elements-media-player", "The root, data-media audio or video",
           states: { "data-armed" => "true once play was pressed on a held source (set in the browser)" }
      part "assistant-ui-elements-media-player-toggle", "The audio play/pause button"
      part "assistant-ui-elements-media-player-seek", "The audio seek range"
      part "assistant-ui-elements-media-player-time", "The audio 'm:ss / m:ss' label"
      part "assistant-ui-elements-media-player-frame", "The video frame"
      part "assistant-ui-elements-media-player-start", "The play button over a held video"
      part "assistant-ui-elements-media-player-meta", "The video title and length"

      def audio? = media == :audio

      # The source may load as the page renders: it is on the page's host
      # or inline, or its origin is listed.
      def preload? = (defined?(@preload) ? @preload : @preload = HREF.can_preload?(src.to_s, media_origins))

      # The source waits for the reader to press play.
      def held? = !preload?

      private

      def show_artwork? = artwork.present? && HREF.can_preload?(artwork, media_origins)
      def show_poster? = poster.present? && HREF.can_preload?(poster, media_origins)

      def ratio_class = RATIOS.fetch(ratio)
      def display_title = title.presence || "Audio"
      def play_label = "Play #{title.presence || 'audio'}"
      def pause_label = "Pause #{title.presence || 'audio'}"
      def seconds = duration_ms && [ duration_ms / 1000.0, 0 ].max
      def length_label = seconds ? format_duration(seconds) : "--:--"
      def meta? = title.present? || !seconds.nil?

      # m:ss, as the original: whole seconds, floored.
      def format_duration(value)
        whole = [ value.floor, 0 ].max
        format("%d:%02d", whole / 60, whole % 60)
      end
    end
  end
end
