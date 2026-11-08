# frozen_string_literal: true

module Community
  module ManifestPostCard
    # A blog post card in four layouts: default (cover image above the text),
    # compact (text only), horizontal (small thumbnail beside the text) and
    # covered (the text laid over a darkened cover image). Each shows an
    # optional category, the title, an excerpt, up to two tags, the author
    # and date, and a read button that links to the post's url.
    #
    # Adapted from Manifest UI's post-card (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest.
    #
    # @example A post card
    #   <%= manifest_post_card(post: { title: "Getting Started", excerpt: "Learn the basics.",
    #                                  category: "Tutorial", tags: %w[Tutorial Components],
    #                                  published_at: "2024-01-15", url: "/posts/getting-started" }) %>
    class Component < Poetry::Core::Component
      helper :manifest_post_card

      VARIANTS = %i[default compact horizontal covered].freeze

      AGENT_RULES = [
        "post: is a hash with title, excerpt, cover_image, author ({ name:, avatar: }), published_at, read_time, tags, category and url; every key is optional.",
        "variant: picks the layout (:default, :compact, :horizontal, :covered); show_image:, show_author: and show_category: hide those parts.",
        "The button is a link to post[:url]; without a url it renders as a plain button for the host to wire."
      ].freeze

      option :post, ActiveModel::Type::Value.new, default: {}.freeze,
                    doc: "The post: { title:, excerpt:, cover_image:, author: { name:, avatar: }, published_at:, read_time:, tags:, category:, url: }."
      option :variant, :symbol, default: :default, doc: "The layout: default, compact, horizontal or covered."
      option :show_image, :boolean, default: true, doc: "Show the cover image (the covered layout always shows it)."
      option :show_author, :boolean, default: true, doc: "Show the author and date."
      option :show_category, :boolean, default: true, doc: "Show the category label."

      validates :variant, inclusion: { in: VARIANTS }

      part "manifest-post-card", "The card"

      private

      def field(key)
        data = post.respond_to?(:to_h) ? post.to_h : {}
        data[key] || data[key.to_s]
      end

      def title = field(:title).presence
      def excerpt = field(:excerpt).presence
      def cover = field(:cover_image).presence
      def category = (show_category ? field(:category).presence : nil)
      def read_time = field(:read_time).presence
      def url = field(:url).presence
      def tags = Array(field(:tags)).first(2)

      def author
        a = field(:author)
        a.respond_to?(:to_h) ? a.to_h.transform_keys(&:to_sym) : {}
      end

      def author_name = author[:name].presence
      def avatar = author[:avatar].presence

      def date
        raw = field(:published_at)
        return if raw.blank?

        value = raw.respond_to?(:strftime) ? raw : Date.parse(raw.to_s)
        value.strftime("%b %-d, %Y")
      rescue ArgumentError
        raw.to_s
      end

      def button_options = url ? { href: url } : {}
    end
  end
end
