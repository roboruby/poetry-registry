# frozen_string_literal: true

module Community
  module AssistantUiElementsInlineCitation
    # Inline citations for an assistant's prose: kind: :paragraph (the
    # default) is InlineCitation, the paragraph that carries them, and
    # kind: :citation is Citation, a numbered chip sitting right after a word
    # that opens a preview card of its source (domain, date, title, snippet
    # and an "Open source" link) on hover or keyboard focus, through Poetry's
    # hover card. The card renders on the server, hidden; Poetry's
    # hover-card controller opens it with no delay, places it above the chip
    # and closes it on leave, blur or Escape.
    #
    # A hover card is for a pointer: focus never moves into it, so its
    # "Open source" link is out of a keyboard's reach, and a touch never
    # opens it. The chip is therefore the link itself when the source has a
    # safe url (the original's is a button that does nothing when pressed):
    # Enter or a tap on the chip opens the source the card previews. A
    # source with no url keeps the button, and its card has no link.
    #
    # The paragraph renders as a div with role="paragraph": the hover card's
    # root and panel are divs, which an HTML parser would push out of a <p>.
    #
    # Adapted from @assistant-ui/elements-inline-citation (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example A cited sentence
    #   <%= assistant_ui_elements_inline_citation do %>Ruby 3.4 made Prism the default parser<%=
    #     assistant_ui_elements_inline_citation(kind: :citation, index: 0,
    #       source: { title: "Ruby 3.4.0 Released", snippet: "...", url: "https://www.ruby-lang.org/" }) %>.<% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_inline_citation

      KINDS = %i[paragraph citation].freeze
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      HREF = Community::AssistantUiElementsHrefHelper

      AGENT_RULES = [
        "kind: :paragraph (default) wraps the cited prose; put each kind: :citation chip right after its word, no space.",
        "source: is { domain:, title:, snippet:, url:, published_at: }; title and snippet are required, url goes through safe_href.",
        "Give a source its url: whenever you have one: the chip is then the link to it, the only way a keyboard or a touch opens the source."
      ].freeze

      option :index, :integer, default: 0, doc: "kind: :citation, the source's zero-based position; the chip shows index + 1."
      option :source, ActiveModel::Type::Value.new, default: {},
             doc: "kind: :citation, { domain:, title:, snippet:, url:, published_at: } (domain falls back to the url's host)."
      option :open, :boolean, default: false, doc: "kind: :citation, renders the card already open (the hover card's open:)."
      style :kind, default: :paragraph, variants: KINDS, doc: "paragraph (InlineCitation) or citation (Citation)."

      validates :kind, inclusion: { in: KINDS }

      part "assistant-ui-elements-inline-citation", "kind: :paragraph, the cited paragraph"
      part "assistant-ui-elements-inline-citation-citation", "kind: :citation, the span around the hover card and its chip " \
                                                             "(the chip itself keeps Poetry's hover-card-trigger slot)"
      part "assistant-ui-elements-inline-citation-card", "The preview body inside the hover card's panel"
      part "assistant-ui-elements-inline-citation-meta", "The domain and date row, only when either exists"
      part "assistant-ui-elements-inline-citation-initial", "The domain's first letter in a small box"
      part "assistant-ui-elements-inline-citation-domain", "The source's domain"
      part "assistant-ui-elements-inline-citation-date", "The publication month, en-US (Dec 2024)"
      part "assistant-ui-elements-inline-citation-title", "The source's title"
      part "assistant-ui-elements-inline-citation-snippet", "The source's snippet"
      part "assistant-ui-elements-inline-citation-open", "The Open source link, only for a safe url"

      def call
        return element_tag(:div, **root_attributes) { content } unless citation?

        element_tag(:span, **root_attributes) do
          render(Poetry::Ui::HoverCard::Component.new(open: open, open_delay: 0, side: :top, side_offset: 8,
                                                      class: "flex", content_class: css(:popup))) do |card|
            card.with_trigger(**chip) { (index.to_i + 1).to_s }
            card_body
          end
        end
      end

      def root_attributes
        return super("data-slot" => "assistant-ui-elements-inline-citation-citation") if citation?

        super("role" => "paragraph")
      end

      private

      def citation? = kind.to_sym == :citation

      def field(key)
        return nil unless source.respond_to?(:[])

        value = source[key] || source[key.to_s]
        value.presence
      end

      def title = field(:title).to_s

      def domain = (@domain ||= field(:domain) || HREF.host_of(field(:url)))

      def href = HREF.safe_href(field(:url))

      # The original's Intl en-US { month: "short", year: "numeric" }; an
      # unparsable date is left out.
      def published_label
        raw = field(:published_at) or return nil
        date = raw.respond_to?(:strftime) ? raw : Date.parse(raw.to_s)
        date.strftime("%b %Y")
      rescue ArgumentError, TypeError, RangeError
        nil
      end

      # The hover card's trigger: a link to the source, or a button where
      # there is nothing to open.
      def chip
        label = "Source #{index.to_i + 1}: #{title}"
        return { tag: :button, type: "button", class: css(:chip, class: "cursor-default"), "aria-label": label } unless href

        { href: href, target: "_blank", rel: "noopener noreferrer", class: css(:chip, class: "cursor-pointer"),
          "aria-label": "#{label} (opens in a new tab)" }
      end

      def card_body
        date = published_label
        element_tag(:div, **element_attributes(:card)) do
          parts = []
          if domain || date
            parts << element_tag(:div, **element_attributes(:meta)) do
              bits = []
              if domain
                bits << element_tag(:span, domain[0].upcase, **element_attributes(:initial))
                bits << element_tag(:span, domain, **element_attributes(:domain))
              end
              bits << element_tag(:span, date, **element_attributes(:date)) if date
              safe_join(bits)
            end
          end
          parts << element_tag(:p, title, **element_attributes(:title, { "class" => css(:title, class: (domain || date) && "mt-2") }))
          parts << element_tag(:p, field(:snippet).to_s, **element_attributes(:snippet))
          if href
            parts << element_tag(:a, **element_attributes(:open, { "href" => href, "target" => "_blank",
                                                                   "rel" => "noopener noreferrer" })) do
              safe_join([ "Open source ", tag.span("(opens in a new tab)", class: "sr-only") ])
            end
          end
          safe_join(parts)
        end
      end
    end
  end
end
