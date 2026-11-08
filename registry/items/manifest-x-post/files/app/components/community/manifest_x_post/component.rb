# frozen_string_literal: true

module Community
  module ManifestXPost
    # An X (Twitter) post card: avatar, author name with a verified badge,
    # handle and time, the post text, and a row of reply, repost, like, view,
    # bookmark and share actions with their counts. With no data it shows a demo post.
    #
    # Adapted from manifest/x-post (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest-ui.
    #
    # @example A post
    #   <%= manifest_x_post(data: { author: "Ada", username: "ada", avatar: "A", content: "Hello", time: "2h", likes: "12" }) %>
    class Component < Poetry::Core::Component
      helper :manifest_x_post

      DEMO = {
        author: "Manifest",
        username: "manifest_ui",
        avatar: "M",
        verified: true,
        content: "Just shipped a new batch of agentic UI components. Build conversational interfaces faster than ever.",
        time: "2h",
        likes: "1.2K",
        retweets: "234",
        replies: "56",
        views: "45.2K"
      }.freeze

      AGENT_RULES = [
        "data: is a hash: author:, username: (no @), avatar: (a letter or an image URL), content:, time:, likes:, retweets:, replies:, views: (display strings), verified: (boolean).",
        "Omit data to show the demo post. The action row shows when any count is given."
      ].freeze

      option :data, ActiveModel::Type::Value.new, doc: "The post, a hash (see the rules); the demo post when omitted."

      part "manifest-x-post", "The root"
      part "manifest-x-post-card", "The bordered card"

      def render? = author.present? || content.present?

      private

      def post = @post ||= (data.presence || DEMO).to_h.deep_transform_keys { it.to_s.underscore }

      def author = post["author"].presence
      def username = post["username"].presence
      def time = post["time"].presence
      def content = post["content"].presence
      def avatar = post["avatar"].presence
      def verified? = post["verified"] == true
      def avatar_image? = avatar.to_s.match?(%r{\A(https?://|/|data:image/)})
      def header? = author || username || time
      def stat(key) = post[key]
      def actions? = %w[replies retweets likes views].any? { post[it].present? }
    end
  end
end
