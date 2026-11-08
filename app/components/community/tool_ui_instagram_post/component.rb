# frozen_string_literal: true

module Community
  module ToolUiInstagramPost
    # An Instagram post in a bordered card: the author with a verified mark,
    # the age of the post and the Instagram logo, a square grid of up to four
    # photos or videos (a "+N" count over the fourth when there are more), like
    # and share buttons with tooltips, and the caption under the handle. With
    # action_url: the buttons post an action field to it.
    #
    # Adapted from tool-ui's instagram-post (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
    # https://github.com/assistant-ui/assistant-ui.
    #
    # @example A post an assistant found
    #   <%= tool_ui_instagram_post(id: post.id, author_name: "Ada", handle: "ada", avatar_url: post.avatar, media: post.media, text: post.caption, created_at: post.posted_at) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_instagram_post

      AGENT_RULES = [
        "media: is a list of hashes with type (image or video), url and alt; only the first four are shown.",
        "action_url: must be http, https or a relative path; the buttons post action=like or action=share to it."
      ].freeze

      option :author_name, :string, required: true, doc: "The author's name, used for the avatar's alt text."
      option :handle, :string, required: true, doc: "The author's handle."
      option :avatar_url, :string, required: true, doc: "The avatar image address."
      option :verified, :boolean, default: false, doc: "Shows the verified badge."
      option :id, :string, doc: "The post's id, written to data-tool-ui-id."
      option :text, :string, doc: "The caption."
      option :media, ActiveModel::Type::Value.new, doc: "Hashes with type (image or video), url and alt."
      option :liked, :boolean, default: false, doc: "Shows the like button filled."
      option :created_at, ActiveModel::Type::Value.new, doc: "When it was posted: a Time or an ISO 8601 string, shown as 3h, 2d, 1w."
      option :action_url, :string, doc: "Where the like and share buttons post; without it they are plain buttons."

      part "tool-ui-instagram-post", "The wrapper around the card"
      part "tool-ui-instagram-post-header", "The author row"
      part "tool-ui-instagram-post-media", "The photo grid"
      part "tool-ui-instagram-post-actions", "The like and share buttons"

      private

      def items = Array(media).map { |m| m.to_h.symbolize_keys }.first(4)

      def extra = Array(media).size - 4

      def posted
        time = created_at.is_a?(String) ? Time.zone.parse(created_at) : created_at
        time&.to_time
      rescue ArgumentError
        nil
      end

      # 45s, 12m, 3h, 2d, 1w, as the original writes it.
      def age
        return unless posted

        seconds = (Time.current - posted).round
        if seconds < 60 then "#{seconds}s"
        elsif seconds < 3600 then "#{(seconds / 60.0).round}m"
        elsif seconds < 86_400 then "#{(seconds / 3600.0).round}h"
        elsif seconds < 604_800 then "#{(seconds / 86_400.0).round}d"
        else "#{(seconds / 604_800.0).round}w"
        end
      end

      def safe_action_url
        candidate = action_url.to_s.strip
        return if candidate.empty? || candidate.match?(/[\u0000-\u001F\u007F]/) || candidate.start_with?("//")
        return candidate if candidate.start_with?("/", "./", "../")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end

      def logo_id = @logo_id ||= poetry_instance_id("tool-ui-instagram-post")

      # Grid cell classes by how many items there are.
      def cell_class(index, count)
        count == 3 && index.zero? ? "row-span-2" : nil
      end
    end
  end
end
