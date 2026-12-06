# frozen_string_literal: true

module Community
  module ToolUiXPost
    # An X (Twitter) post in a bordered card: the avatar, the author with a
    # verified mark, handle and age, the X logo, the text, an image or video,
    # then either a quoted post or a link preview (a quote wins), and like and
    # share buttons with tooltips. With action_url: the buttons post an action
    # field to it.
    #
    # Adapted from tool-ui's x-post (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
    # https://github.com/assistant-ui/assistant-ui.
    #
    # @example A post an assistant found
    #   <%= tool_ui_x_post(id: post.id, author_name: "Ada", handle: "ada", avatar_url: post.avatar, text: post.text, likes: 42, created_at: post.posted_at) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_x_post

      AGENT_RULES = [
        "media: is a hash with type (image or video), url, alt and optional aspect_ratio (1:1, 4:3, 16:9).",
        "quoted_post: is a hash with author_name, handle, avatar_url, verified, text, created_at and media (url, alt); when present the link preview is not shown.",
        "link_preview: and action_url: must be http, https or a relative path; the buttons post action=like or action=share to action_url."
      ].freeze

      option :author_name, :string, required: true, doc: "The author's name."
      option :handle, :string, required: true, doc: "The author's handle, without the @."
      option :avatar_url, :string, required: true, doc: "The avatar image address."
      option :verified, :boolean, default: false, doc: "Shows the verified badge."
      option :id, :string, doc: "The post's id, written to data-tool-ui-id."
      option :text, :string, doc: "The post text."
      option :media, ActiveModel::Type::Value.new, doc: "A hash with type (image or video), url, alt and aspect_ratio."
      option :quoted_post, ActiveModel::Type::Value.new, doc: "A hash for a quoted post: author_name, handle, avatar_url, verified, text, created_at, media."
      option :link_preview, ActiveModel::Type::Value.new, doc: "A hash with url, title, description, image_url and domain."
      option :likes, :integer, doc: "The like count; omit to show none."
      option :liked, :boolean, default: false, doc: "Shows the like button in its liked colour."
      option :created_at, ActiveModel::Type::Value.new, doc: "A Time or an ISO 8601 string, shown as 3h, 2d, 1w."
      option :action_url, :string, doc: "Where the like and share buttons post; without it they are plain buttons."

      part "tool-ui-x-post", "The wrapper around the card"
      part "tool-ui-x-post-media", "The image or video"
      part "tool-ui-x-post-actions", "The like and share buttons"

      private

      def media_hash = media.present? ? media.to_h.symbolize_keys : nil

      def quote = quoted_post.present? ? quoted_post.to_h.symbolize_keys : nil

      def preview = link_preview.present? ? link_preview.to_h.symbolize_keys : nil

      def aspect(value)
        case value.to_s
        when "1:1" then "1"
        when "4:3" then "4/3"
        else "16/9"
        end
      end

      def parse_time(value)
        time = value.is_a?(String) ? Time.zone.parse(value) : value
        time&.to_time
      rescue ArgumentError
        nil
      end

      # 45s, 12m, 3h, 2d, 1w, as the original writes it.
      def age(value)
        time = parse_time(value)
        return unless time

        seconds = (Time.current - time).round
        if seconds < 60 then "#{seconds}s"
        elsif seconds < 3600 then "#{(seconds / 60.0).round}m"
        elsif seconds < 86_400 then "#{(seconds / 3600.0).round}h"
        elsif seconds < 604_800 then "#{(seconds / 86_400.0).round}d"
        else "#{(seconds / 604_800.0).round}w"
        end
      end

      def count_text(count)
        if count >= 1_000_000 then format("%.1fM", count / 1_000_000.0)
        elsif count >= 1_000 then format("%.1fK", count / 1_000.0)
        else count.to_s
        end
      end

      def safe_url(value)
        candidate = value.to_s.strip
        return if candidate.empty? || candidate.match?(/[\u0000-\u001F\u007F]/) || candidate.start_with?("//")
        return candidate if candidate.start_with?("/", "./", "../", "?", "#")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end

      def safe_action_url = safe_url(action_url)

      def domain_of(url)
        URI.parse(url.to_s).host.to_s.delete_prefix("www.")
      rescue URI::InvalidURIError
        ""
      end
    end
  end
end
