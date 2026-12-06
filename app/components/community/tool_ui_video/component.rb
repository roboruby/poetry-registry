# frozen_string_literal: true

module Community
  module ToolUiVideo
    # A video in a bordered card: the native player with its controls, a
    # title with Watch and Open over the top of the frame on hover and
    # focus, and the description, source, length and date below. Watch
    # plays or pauses; Open links to the video's page, http and https only.
    #
    # Adapted from tool-ui's video (MIT, Copyright (c) 2025 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/tool-ui.
    #
    # @example A clip an assistant found
    #   <%= tool_ui_video(src: clip.url, poster: clip.poster, title: clip.title, href: clip.page_url,
    #                     source: "YouTube", duration_ms: clip.duration_ms, created_at: clip.published_at) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_video

      RATIOS = { "16:9" => "aspect-video", "4:3" => "aspect-[4/3]", "1:1" => "aspect-square", "9:16" => "aspect-[9/16]" }.freeze
      FITS = %i[cover contain].freeze

      AGENT_RULES = [
        "src: is the video file; poster: the still shown before it plays. href: is the video's page and must be http or https.",
        "The video starts muted; autoplay: false waits for the viewer."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-video" do
            register
          end
        end
        on :video do
          controller :"community--tool-ui-video" do
            target :video
            action :played, on: :play
            action :paused, on: :pause
            action :volume_changed, on: :volumechange
          end
        end
        on :watch do
          controller :"community--tool-ui-video" do
            action :toggle, on: :click
          end
        end
      end

      option :src, :string, required: true, doc: "The video file."
      option :poster, :string, doc: "The still shown before the video plays."
      option :title, :string, doc: "The title over the frame."
      option :description, :string, doc: "A line or two below the frame."
      option :href, :string, doc: "The video's page, opened by Open; http and https only."
      option :source, :string, doc: "Where the video is from, such as a site's name."
      option :duration_ms, :integer, doc: "The length, in milliseconds."
      option :created_at, ActiveModel::Type::Value.new, doc: "When the video was published, a Time, Date or ISO 8601 string."
      option :ratio, :string, default: "16:9", doc: "The frame's proportions: 16:9, 4:3, 1:1 or 9:16."
      option :fit, :symbol, default: :cover, doc: "How the video fills the frame: cover or contain."
      option :autoplay, :boolean, default: true, doc: "Starts playing, muted, when the page loads."

      validates :ratio, inclusion: { in: RATIOS.keys }
      validates :fit, inclusion: { in: FITS }

      part "tool-ui-video", "The article root"
      part "tool-ui-video-frame", "The frame holding the player and the overlay"
      part "tool-ui-video-overlay", "The title, Watch and Open, shown on hover and focus"
      part "tool-ui-video-meta", "The description, source, length and date"

      private

      def ratio_class = RATIOS.fetch(ratio)

      # The page link, if it is http or https.
      def safe_href
        uri = URI.parse(href.to_s)
        href if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end

      def overlay? = title.present? || safe_href

      def published
        return if created_at.blank?

        time = created_at.respond_to?(:to_date) ? created_at : Time.iso8601(created_at.to_s)
        time.to_date
      rescue ArgumentError
        nil
      end

      # m:ss, or h:mm:ss past an hour.
      def duration
        return unless duration_ms

        seconds = duration_ms / 1000
        hours, rest = seconds.divmod(3600)
        minutes, secs = rest.divmod(60)
        hours.positive? ? format("%d:%02d:%02d", hours, minutes, secs) : format("%d:%02d", minutes, secs)
      end

      def meta? = [ description, source, duration, published ].any?(&:present?)
    end
  end
end
