# frozen_string_literal: true

module Community
  module ToolUiCitation
    # The sources behind an answer, three ways: default stacks a card per
    # source (domain, author and date over the title and a snippet), inline
    # sets them as compact domain chips that preview the source on hover
    # and focus, and stacked folds them into overlapping favicons with a
    # count that opens the full list. max_visible: keeps the first few and
    # puts the rest behind a "+N more" list. Every source is a real link
    # that opens in a new tab, http and https (or relative) only.
    #
    # Adapted from tool-ui's citation (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The sources a search tool returned
    #   <%= tool_ui_citation(citations: result.sources, variant: :inline, max_visible: 3) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_citation

      VARIANTS = %i[default inline stacked].freeze
      TYPES = { "webpage" => :globe, "document" => :"file-text", "article" => :newspaper,
                "api" => :database, "code" => :"code-xml", "other" => :file }.freeze
      STACK_SIZE = 4
      STACK_Z = %w[z-4 z-3 z-2 z-1].freeze

      Source = Data.define(:href, :title, :snippet, :domain, :given_domain, :favicon, :author, :published_at, :icon,
                           :locale)

      AGENT_RULES = [
        "citations: is an array of hashes: href: and title: required; snippet:, domain:, favicon:, author:, " \
        "published_at: (ISO 8601), type: (webpage, document, article, api, code, other) and locale: optional.",
        "domain: defaults to the href's host without www; a favicon: URL replaces the type icon."
      ].freeze

      style :variant, default: :default, variants: VARIANTS,
                      doc: "default: a card per source; inline: domain chips with a hover preview; stacked: favicons and a count."

      option :citations, ActiveModel::Type::Value.new, required: true, doc: "The sources, an array of hashes (see the rules)."
      option :max_visible, :integer, doc: "Shows this many and lists the rest behind +N more (default and inline)."
      option :locale, :string, default: "en-US", doc: "The sources' language, for lang and the date."

      part "tool-ui-citation", "The list root, laid out by the variant"
      part "tool-ui-citation-card", "One source as a card (default)"
      part "tool-ui-citation-stack", "The favicons and the count that open the list (stacked)"

      private

      def sources
        @sources ||= Array(citations).filter_map { normalize(it) }
      end

      def visible = truncated? ? sources.first(max_visible) : sources

      def overflow = truncated? ? sources.drop(max_visible) : []

      def truncated? = max_visible && variant != :stacked && sources.size > max_visible

      def stack = sources.first(STACK_SIZE)

      def stack_rest = [ sources.size - STACK_SIZE, 0 ].max

      def stack_z(index) = STACK_Z.fetch(index, "z-0")

      def count_label(count)
        t("community.tool_ui_citation.sources", count:, default: { one: "%{count} source", other: "%{count} sources" })
      end

      def normalize(raw)
        data = raw.to_h.transform_keys { it.to_s.underscore }
        return if data["title"].blank?

        href = safe_href(data["href"])
        Source.new(href:, title: data["title"], snippet: data["snippet"].presence,
                   domain: data["domain"].presence || domain_of(data["href"]), given_domain: data["domain"].presence,
                   favicon: safe_href(data["favicon"]), author: data["author"].presence,
                   published_at: date_of(data["published_at"]), icon: TYPES.fetch(data["type"].to_s, :globe),
                   locale: data["locale"].presence || locale)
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

      def domain_of(href)
        URI.parse(href.to_s).host&.delete_prefix("www.")
      rescue URI::InvalidURIError
        nil
      end

      def date_of(value)
        return if value.blank?

        value.respond_to?(:to_date) && !value.is_a?(String) ? value.to_date : Time.iso8601(value.to_s).to_date
      rescue ArgumentError
        nil
      end

      def link_attributes(source)
        source.href ? { href: source.href, target: "_blank", rel: "noopener noreferrer" } : {}
      end

      # The type icon, or the source's favicon when it has one.
      def source_icon(source, size: :sm)
        if source.favicon
          tag.img(src: source.favicon, alt: "", "aria-hidden": "true", width: size == :sm ? 14 : 16,
                  height: size == :sm ? 14 : 16, class: css(size == :sm ? :favicon : :favicon_lg))
        else
          render Poetry::Ui::Icon::Component.new(name: source.icon, class: css(size == :sm ? :icon : :icon_lg))
        end
      end

      # The scrolling list of sources inside a "+N more" or stacked panel.
      # A row shows the domain under the title only when the source gives
      # one, as the original's list does (the cards and chips derive it).
      def source_list(list)
        tag.div(class: css(:list)) do
          safe_join(list.map do |source|
            element_tag(source.href ? :a : :div, class: css(:item), **link_attributes(source)) do
              safe_join([
                source_icon(source, size: :lg),
                tag.div(class: "min-w-0 flex-1") do
                  safe_join([ tag.p(source.title, class: css(:item_title)),
                              (tag.p(source.given_domain, class: css(:item_domain)) if source.given_domain) ].compact)
                end,
                (render(Poetry::Ui::Icon::Component.new(name: :"external-link", class: css(:item_external))) if source.href)
              ].compact)
            end
          end)
        end
      end
    end
  end
end
