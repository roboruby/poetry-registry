# frozen_string_literal: true

module Community
  module ToolUiLinkedinPost
    # A LinkedIn post in a bordered card: the author with a headline and
    # how long ago it was posted, the text (folded behind "see more" past
    # 280 characters), one image or video or else a link preview, and Like
    # and Share. Like toggles at once; both dispatch an event
    # (community--tool-ui-linkedin-post:like, :share) for the host to act on.
    #
    # Adapted from tool-ui's linkedin-post (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A post an assistant drafted
    #   <%= tool_ui_linkedin_post(post: { author: { name: "Ada", avatar_url: url }, text: "Shipped." }) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_linkedin_post

      PREVIEW_LENGTH = 280

      Author = Data.define(:name, :avatar_url, :headline)
      Media = Data.define(:type, :url, :alt)
      Preview = Data.define(:href, :title, :domain, :image_url)

      AGENT_RULES = [
        "post: is a hash: author: {name:, avatar_url:, headline:} required; text:, media: {type: image or video, url:, alt:}, " \
        "link_preview: {url:, title:, domain:, image_url:}, stats: {is_liked:} and created_at: (ISO 8601) optional.",
        "A link preview shows only when the post has no media."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-linkedin-post" do
            register
          end
        end
        on :more do
          controller :"community--tool-ui-linkedin-post" do
            target :more
            action :expand, on: :click
          end
        end
        on :full do
          controller :"community--tool-ui-linkedin-post" do
            target :full
          end
        end
        on :preview_text do
          controller :"community--tool-ui-linkedin-post" do
            target :short
          end
        end
        on :like do
          controller :"community--tool-ui-linkedin-post" do
            action :like, on: :click
          end
        end
        on :share do
          controller :"community--tool-ui-linkedin-post" do
            action :share, on: :click
          end
        end
      end

      option :post, ActiveModel::Type::Value.new, required: true, doc: "The post, a hash (see the rules)."
      option :now, ActiveModel::Type::Value.new, doc: "The moment 'ago' counts from; defaults to the current time."

      part "tool-ui-linkedin-post", "The root"
      part "tool-ui-linkedin-post-card", "The bordered card"
      part "tool-ui-linkedin-post-actions", "The Like and Share row"

      private

      def data = @data ||= post.to_h.deep_transform_keys { it.to_s.underscore }

      def author
        @author ||= begin
          a = data["author"].to_h
          Author.new(name: a["name"].to_s, avatar_url: safe_src(a["avatar_url"]), headline: a["headline"].presence)
        end
      end

      def text = data["text"].presence

      def truncated? = text && text.length > PREVIEW_LENGTH

      def short_text = "#{text[0, PREVIEW_LENGTH]}..."

      def media
        m = data["media"]
        return unless m.present? && safe_src(m["url"])

        Media.new(type: m["type"].to_s, url: safe_src(m["url"]), alt: m["alt"].to_s)
      end

      def preview
        return if media

        l = data["link_preview"]
        return unless l.present?

        Preview.new(href: safe_href(l["url"]), title: l["title"].presence,
                    domain: l["domain"].presence || domain_of(l["url"]), image_url: safe_src(l["image_url"]))
      end

      def liked? = data.dig("stats", "is_liked") ? true : false

      def posted_ago
        return if data["created_at"].blank?

        seconds = ((now || Time.current).to_time - Time.iso8601(data["created_at"].to_s)).round
        case seconds
        when ...60 then "#{[ seconds, 0 ].max}s"
        when ...3600 then "#{(seconds / 60.0).round}m"
        when ...86_400 then "#{(seconds / 3600.0).round}h"
        when ...604_800 then "#{(seconds / 86_400.0).round}d"
        else "#{(seconds / 604_800.0).round}w"
        end
      rescue ArgumentError
        nil
      end

      # http(s) URLs and relative paths; anything else (javascript:, //host) is dropped.
      def safe_href(value)
        candidate = value.to_s.strip
        return if candidate.empty? || candidate.start_with?("//") || candidate.match?(/[[:cntrl:]]/)
        return candidate if candidate.start_with?("/", "./", "../", "?", "#")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end

      # An image address: safe_href, or an inline data:image URI.
      def safe_src(value) = value.to_s.strip.match?(/\Adata:image\/(png|jpe?g|gif|webp|svg\+xml)[;,]/i) ? value.to_s.strip : safe_href(value)

      def domain_of(href)
        URI.parse(href.to_s).host&.delete_prefix("www.")
      rescue URI::InvalidURIError
        nil
      end
    end
  end
end
