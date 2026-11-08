# frozen_string_literal: true

module Community
  module ManifestPostDetail
    # A blog post shown three ways: an inline card and a picture-in-picture
    # card (cover, category, title, excerpt, tags, author, date, read time and
    # a Read button), or a fullscreen Medium-style article with cover, tags,
    # author byline, the sanitized HTML body and related posts. Tags past the
    # second fold into a +N chip whose tooltip lists the rest. With no data it
    # shows a demo post.
    #
    # Adapted from manifest/post-detail (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest.
    #
    # @example An inline card that opens the full post
    #   <%= manifest_post_detail(data: { post: { title: "Hello", tags: %w[Ruby] } }, read_url: "/posts/1") %>
    class Component < Poetry::Core::Component
      helper :manifest_post_detail

      MODES = %i[inline pip fullscreen].freeze
      ALLOWED_TAGS = %w[p br b i em strong a ul ol li h1 h2 h3 h4 h5 h6 blockquote code pre span div img figure figcaption hr].freeze
      ALLOWED_ATTRIBUTES = %w[href target rel title src alt width height class id].freeze

      DEMO_POST = {
        title: "Getting Started with Agentic UI Components",
        excerpt: "Learn how to build conversational interfaces with our comprehensive component library designed for AI-powered applications.",
        cover_image: "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800",
        author: { name: "Sarah Chen", avatar: "https://i.pravatar.cc/150?u=sarah" },
        published_at: "2024-01-15",
        read_time: "5 min read",
        tags: %w[Tutorial Components AI React TypeScript],
        category: "Tutorial"
      }.freeze
      DEMO = {
        post: DEMO_POST,
        content: <<~HTML,
          <p>Building modern AI-powered applications requires a new approach to UI design. Traditional web components don't always translate well to conversational interfaces, where context and flow are paramount.</p>
          <p>Our Agentic UI component library provides a collection of purpose-built components that work seamlessly within chat interfaces. From payment flows to product displays, each component is designed with the unique constraints of conversational UIs in mind.</p>
          <h2>Key Features</h2>
          <p>Each component supports three display modes: inline (within the chat flow), fullscreen (for complex interactions), and picture-in-picture (persistent visibility). This flexibility allows you to create rich, interactive experiences without breaking the conversational flow.</p>
          <p>Components are designed mobile-first and touch-friendly, ensuring a great experience across all devices. They automatically adapt to light and dark themes, and integrate seamlessly with MCP tools for backend communication.</p>
        HTML
        related_posts: [
          { title: "Designing for Conversational Interfaces", excerpt: "Best practices for creating intuitive UI components that work within chat environments.",
            cover_image: "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800", read_time: "8 min read",
            url: "https://example.com/posts/designing-conversational-interfaces" },
          { title: "MCP Integration Patterns", excerpt: "How to leverage Model Context Protocol for seamless backend communication.",
            cover_image: "https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=800", read_time: "12 min read",
            url: "https://example.com/posts/mcp-integration-patterns" }
        ]
      }.freeze

      AGENT_RULES = [
        "data: is a hash: post: { title:, excerpt:, cover_image:, category:, author: { name:, avatar: }, published_at: (ISO date), read_time:, tags: [] }, " \
        "content: (HTML; sanitized to an allowlist) and related_posts: (posts with url:). camelCase keys work too. Omit data for the demo.",
        "display_mode: :inline (default) and :pip are compact cards with truncated text; :fullscreen is the whole article with related posts.",
        "read_url: is where Read and the expand control go; without it they are inert buttons."
      ].freeze

      option :data, ActiveModel::Type::Value.new, doc: "The post, its HTML content and related posts (see the rules); the demo when omitted."
      option :display_mode, :symbol, default: :inline, doc: "inline, pip or fullscreen."
      option :show_cover, :boolean, default: true, doc: "Shows the cover image."
      option :show_author, :boolean, default: true, doc: "Shows the author's name and avatar."
      option :read_url, :string, doc: "Where the Read button and the expand control go."

      validates :display_mode, inclusion: { in: MODES }

      part "manifest-post-detail", "The root"
      part "manifest-post-detail-card", "The inline or picture-in-picture card"
      part "manifest-post-detail-article", "The fullscreen article"
      part "manifest-post-detail-content", "The sanitized HTML body"
      part "manifest-post-detail-related", "The related posts list"

      private

      def resolved = @resolved ||= (data.presence || DEMO).to_h.deep_transform_keys { it.to_s.underscore }
      def post = resolved["post"].is_a?(Hash) ? resolved["post"] : {}
      def author = post["author"].is_a?(Hash) ? post["author"] : {}
      def tags = Array(post["tags"]).map(&:to_s).reject(&:empty?)
      def cover = show_cover && safe_href(post["cover_image"])
      def avatar = safe_href(author["avatar"])
      def related_posts = Array(resolved["related_posts"]).select { it.is_a?(Hash) }
      def fullscreen? = display_mode == :fullscreen
      def inline? = display_mode == :inline
      def read_href = safe_href(read_url)

      def body_html
        html = resolved["content"].to_s
        sanitize(html, tags: ALLOWED_TAGS, attributes: ALLOWED_ATTRIBUTES) if html.present?
      end

      def formatted_date
        value = post["published_at"].presence or return
        Date.parse(value.to_s).strftime("%B %-d, %Y")
      rescue Date::Error
        value.to_s
      end

      def tag_list(size)
        klass = css(size == :small ? :tag_small : :tag_default)
        chips = tags.first(2).map { content_tag(:span, it, class: klass) }
        rest = tags.drop(2)
        chips << more_tooltip(rest, klass) if rest.any?
        safe_join(chips)
      end

      def more_tooltip(rest, klass)
        render(Poetry::Ui::Tooltip::Component.new) do |tooltip|
          tooltip.with_trigger(compose: true) do |wiring|
            content_tag(:span, "+#{rest.size}", **wiring, tabindex: 0, class: "#{klass} cursor-default")
          end
          rest.join(", ")
        end
      end

      def meta_icon(name, size) = render(Poetry::Ui::Icon::Component.new(name: name, class: size))

      # http(s) URLs, relative paths and fragments; anything else (javascript:, //host) is dropped.
      def safe_href(value)
        candidate = value.to_s.strip
        return if candidate.empty? || candidate.start_with?("//") || candidate.match?(/[[:cntrl:]]/)
        return candidate if candidate.start_with?("/", "./", "../", "#")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end
    end
  end
end
