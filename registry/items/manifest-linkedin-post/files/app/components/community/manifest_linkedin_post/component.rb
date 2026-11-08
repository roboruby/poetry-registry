# frozen_string_literal: true

module Community
  module ManifestLinkedinPost
    # A LinkedIn post card: the author with headline and time, the post text
    # with hashtags and links highlighted, clamped to a number of lines with a
    # "...more" button when it overflows, an optional image, reaction icons
    # with counts, and an optional Repost link. With no data it shows a demo post.
    #
    # Adapted from manifest/linkedin-post (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest.
    #
    # @example A post
    #   <%= manifest_linkedin_post(data: { author: "Ada", avatar: "A", content: "Shipped #ruby", time: "2h" }) %>
    class Component < Poetry::Core::Component
      helper :manifest_linkedin_post

      REACTIONS = %w[like celebrate support love insightful funny].freeze
      DEMO = {
        author: "Manifest",
        headline: "Manifest UI | Open Source",
        avatar: "M",
        content: "Excited to announce our latest milestone! We've just crossed 10,000 developers using Manifest to build agentic UIs.",
        time: "1d",
        reactions: "1,234",
        top_reactions: %w[like celebrate love],
        comments: "56",
        reposts: "12",
        post_url: "https://linkedin.com/posts/manifest-123",
        repost_url: "https://linkedin.com/shareArticle?url=..."
      }.freeze

      AGENT_RULES = [
        "data: is a hash: author:, headline:, avatar: (a letter or an image URL), content: (hashtags and URLs are highlighted), time:, image: (URL), " \
        "reactions:, comments:, reposts: (display strings), top_reactions: (up to 3 of like, celebrate, support, love, insightful, funny), post_url:, repost_url:.",
        "Omit data to show the demo post. The Repost footer shows only with repost_url."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-linkedin-post" do
            register
          end
        end
        on :content do
          controller :"community--manifest-linkedin-post" do
            target :content
          end
        end
        on :more do
          controller :"community--manifest-linkedin-post" do
            target :more
            action :expand, on: :click
          end
        end
      end

      option :data, ActiveModel::Type::Value.new, doc: "The post, a hash (see the rules); the demo post when omitted."
      option :max_lines, :integer, default: 3, doc: "Lines of text shown before the rest folds behind ...more."

      part "manifest-linkedin-post", "The root"
      part "manifest-linkedin-post-card", "The bordered card"

      private

      def post = @post ||= (data.presence || DEMO).to_h.deep_transform_keys { it.to_s.underscore }

      def author = post["author"]
      def headline = post["headline"]
      def avatar = post["avatar"].presence
      def time = post["time"]
      def reactions = post["reactions"].presence
      def comments = post["comments"].presence
      def reposts = post["reposts"].presence
      def post_url = safe_href(post["post_url"])
      def repost_url = safe_href(post["repost_url"])
      def image = safe_href(post["image"]) || inline_image(post["image"])
      def top_reactions = Array(post["top_reactions"]).map(&:to_s).select { REACTIONS.include?(it) }.first(3).map(&:to_sym)
      def engagement? = reactions || comments || reposts
      def avatar_image? = avatar.to_s.match?(%r{\A(https?://|/|data:image/)})

      def formatted_content
        parts = post["content"].to_s.split(/(#\w+|https?:\/\/[^\s]+)/).reject(&:empty?)
        safe_join(parts.map do |part|
          if part.start_with?("#")
            tag.span(part, class: css(:link))
          elsif part.start_with?("http")
            tag.a(part, href: safe_href(part), target: "_blank", rel: "noopener noreferrer", class: "#{css(:link)} hover:underline")
          else
            part
          end
        end)
      end

      def inline_image(value) = value.to_s.strip.match?(/\Adata:image\/(png|jpe?g|gif|webp|svg\+xml)[;,]/i) ? value.to_s.strip : nil

      # http(s) URLs and relative paths; anything else (javascript:, //host) is dropped.
      def safe_href(value)
        candidate = value.to_s.strip
        return if candidate.empty? || candidate.start_with?("//") || candidate.match?(/[[:cntrl:]]/)
        return candidate if candidate.start_with?("/", "./", "../")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end
    end
  end
end
