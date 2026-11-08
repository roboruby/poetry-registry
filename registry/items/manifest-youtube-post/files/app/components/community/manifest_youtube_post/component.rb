# frozen_string_literal: true

module Community
  module ManifestYoutubePost
    # A YouTube video card in a bordered frame: a 16:9 thumbnail with the
    # YouTube play button and a duration badge, then the channel avatar, the
    # title, the channel with a verified badge, the views and age, and a menu
    # (save, share, not interested, report). Clicking play swaps the thumbnail
    # for the embedded player. Parts left out are left off; with no title,
    # thumbnail or video id nothing renders.
    #
    # Adapted from manifest's youtube-post (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest-ui.
    #
    # @example A video
    #   <%= manifest_youtube_post(channel: "Manifest", avatar: "M", title: "Building Agentic UIs", views: "12K", time: "3 days ago",
    #                             duration: "15:42", thumbnail: url, video_id: "abc123", verified: true) %>
    class Component < Poetry::Core::Component
      helper :manifest_youtube_post

      AGENT_RULES = [
        "views:, time: and duration: are shown as given; format them before passing (\"12K\", \"3 days ago\", \"15:42\").",
        "video_id: is the YouTube id; without it the card has no play button.",
        "avatar: is one letter, or an image address (http, https or a path)."
      ].freeze

      EMBED = "https://www.youtube.com/embed/"
      MENU = [
        [ :bookmark, "Save to Watch later" ], [ :share, "Share" ], :separator, [ :"eye-off", "Not interested" ], [ :flag, "Report" ]
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-youtube-post" do
            register
          end
        end
        on :stage do
          controller :"community--manifest-youtube-post" do
            target :stage
          end
        end
        on :play do
          controller :"community--manifest-youtube-post" do
            action :play, on: :click
          end
        end
      end

      option :channel, :string, doc: "The channel name."
      option :avatar, :string, doc: "A letter shown in the avatar, or an image address."
      option :title, :string, doc: "The video title."
      option :views, :string, doc: "The formatted view count, like 12K."
      option :time, :string, doc: "How long ago it was published, like 3 days ago."
      option :duration, :string, doc: "The length, like 15:42."
      option :thumbnail, :string, doc: "The thumbnail's address."
      option :verified, :boolean, default: false, doc: "Shows the verified badge."
      option :video_id, :string, doc: "The YouTube video id, played in an embed when the thumbnail is clicked."

      part "manifest-youtube-post", "The bordered card"
      part "manifest-youtube-post-stage", "The 16:9 area holding the thumbnail or the player"
      part "manifest-youtube-post-info", "The avatar, title, channel, views and menu"

      private

      def render? = title.present? || thumbnail.present? || video_id.present?

      def stage? = thumbnail.present? || video_id.present?

      def info? = channel.present? || title.present?

      def embed_url = video_id.present? ? "#{EMBED}#{ERB::Util.url_encode(video_id)}?autoplay=1" : ""

      def avatar_image? = avatar.to_s.match?(%r{\A(https?://|/)})

      def stats = [ views, time ].select(&:present?).join(" • ")
    end
  end
end
