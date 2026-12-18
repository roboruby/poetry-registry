# frozen_string_literal: true

module Community
  module ToolUiLinkPreview
    # A link preview in a bordered card: an optional image at the chosen
    # proportions, then the site (a round favicon, or a globe, and its
    # domain), a title and a description, each held to two lines. The whole
    # card is the link; only http, https and relative links are followed.
    #
    # Adapted from tool-ui's link-preview (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A page an assistant found
    #   <%= tool_ui_link_preview(href: page.url, title: page.title, description: page.summary,
    #                            image: page.og_image, domain: "example.com") %>
    class Component < Poetry::Core::Component
      helper :tool_ui_link_preview

      RATIOS = { "auto" => "aspect-[5/3]", "1:1" => "aspect-square", "4:3" => "aspect-[4/3]", "16:9" => "aspect-video", "9:16" => "aspect-[9/16]" }.freeze
      FITS = %i[cover contain].freeze

      AGENT_RULES = [
        "href: is required and must be http, https or a relative path; anything else leaves the card unlinked.",
        "image: and favicon: are addresses; the card bundles no pictures."
      ].freeze

      option :href, :string, required: true, doc: "Where the card links to."
      # The href is read through the card's own check (only http, https and
      # relative links are followed), so Poetry's script guard leaves it here.
      checks_its_addresses :href
      option :title, :string, doc: "The page's title."
      option :description, :string, doc: "A line or two about the page."
      option :image, :string, doc: "The preview image address."
      option :domain, :string, doc: "The site, such as its domain."
      option :favicon, :string, doc: "A small round icon address for the site."
      option :ratio, :string, default: "16:9", doc: "The image's proportions: auto, 1:1, 4:3, 16:9 or 9:16."
      option :fit, :symbol, default: :cover, doc: "How the image fills its frame: cover or contain."
      option :locale, :string, default: "en-US", doc: "The language of the card's text."

      validates :ratio, inclusion: { in: RATIOS.keys }
      validates :fit, inclusion: { in: FITS }

      part "tool-ui-link-preview", "The article root"
      part "tool-ui-link-preview-image", "The frame holding the image"
      part "tool-ui-link-preview-body", "The site, title and description"

      private

      def ratio_class = RATIOS.fetch(ratio)

      # http, https and relative links only.
      def safe(url)
        candidate = url.to_s.strip
        return if candidate.empty? || candidate.match?(/[\u0000-\u001F\u007F]/) || candidate.start_with?("//")
        return candidate if candidate.start_with?("/", "./", "../", "?", "#")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end

      def page_href = safe(href)

      def favicon_src = safe(favicon)

      def card_tag = page_href ? :a : :div

      def card_attributes
        page_href ? { href: page_href, target: "_blank", rel: "noopener noreferrer", class: class_names(css(:card), css(:link)) } : { class: css(:card) }
      end
    end
  end
end
