# frozen_string_literal: true

module Community
  module AssistantUiElementsSources
    # A citation pill ("Sources 3", with up to three domain badges) that opens
    # into source cards, in a two-column grid or a list.
    #
    # sources: is a list of { domain:, title:, url:, snippet:, author:,
    # published_at: } hashes (symbol or string keys; only title is required),
    # the original's Source interface rather than the source message part.
    # open: is the starting state; the pill flips it in the browser through
    # Poetry's collapsible (the original's onOpenChange has no server meaning
    # and is dropped). hide_trigger: true is the original without a trigger:
    # the cards are rendered only when open. A card is a link when its url
    # passes safe_href, else a div.
    #
    # Adapted from assistant-ui's elements-sources (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_sources(sources: citations, open: false, layout: "list") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_sources

      AGENT_RULES = [
        "sources: is a list of {domain:, title:, url:, snippet:, author:, published_at:}; only title is required.",
        "open: is the starting state and the pill flips it in the browser; hide_trigger: true renders the cards only when open.",
        "Every url passes safe_href; an unsafe or missing url renders the card as a plain div."
      ].freeze

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      HREF = Community::AssistantUiElementsHrefHelper

      MONTHS = %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec].freeze
      SLOT = "assistant-ui-elements-sources"

      option :sources, ActiveModel::Type::Value.new, default: [], doc: "The sources: hashes {domain:, title:, url:, snippet:, author:, published_at:}."
      option :open, :boolean, default: false, doc: "The starting state of the cards."
      option :layout, :string, default: "grid", doc: "\"grid\" (two columns) or \"list\"."
      option :hide_trigger, :boolean, default: false, doc: "Drop the pill; the cards render only when open."
      option :locale, :string, default: "en-US", doc: "The locale of the published month; en-US when the host has no such locale."
      option :id, :string, doc: "The root DOM id."

      part SLOT, "The root", states: { "data-layout" => "grid or list" }
      part "#{SLOT}-trigger", "The pill that opens the cards"
      part "#{SLOT}-badge", "One round domain initial inside the pill"
      part "#{SLOT}-count", "The number of sources"
      part "#{SLOT}-chevron", "The pill's chevron"
      part "#{SLOT}-panel", "The cards"
      part "#{SLOT}-card", "One source", states: { "data-linked" => "true when the card is a link" }
      part "#{SLOT}-glyph", "A domain's initial"
      part "#{SLOT}-title", "The source's title"
      part "#{SLOT}-domain", "The source's domain"
      part "#{SLOT}-snippet", "The source's snippet"
      part "#{SLOT}-meta", "The author and month"

      TRIGGER = "#{SURFACES::FIELD_INTERACTIVE} group/trigger text-foreground/60 hover:text-foreground/90 inline-flex w-fit " \
                "items-center gap-1.5 rounded-full px-3.5 py-2 text-xs outline-none"
      BADGE = "bg-foreground/[0.08] text-muted-foreground ring-background dark:ring-popover flex size-4 items-center " \
              "justify-center rounded-full text-[8px] font-medium ring-1"
      CHEVRON = "size-3 shrink-0 opacity-60 transition-transform duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] " \
                "group-data-panel-open/trigger:rotate-180 motion-reduce:transition-none"
      PANEL = "#{SURFACES::COLLAPSE_PANEL} outline-none"
      LIST_CARD = "focus-visible:ring-foreground/20 hover:bg-foreground/[0.03] flex flex-col gap-1 rounded-xl px-2.5 py-1.5 " \
                  "transition-colors duration-300 outline-none focus-visible:ring-1 focus-visible:ring-inset motion-reduce:transition-none"
      GRID_CARD = "#{SURFACES::PAPER} focus-visible:ring-foreground/20 flex flex-col gap-1.5 rounded-2xl p-3 " \
                  "transition-transform duration-150 outline-none hover:-translate-y-px focus-visible:ring-1 focus-visible:ring-inset motion-reduce:transition-none"
      GLYPH = "bg-foreground/[0.06] text-muted-foreground flex size-4 shrink-0 items-center justify-center rounded text-[9px] font-medium"

      def root_attributes
        attrs = { class: "w-full max-w-sm", data: { slot: SLOT, layout: list? ? "list" : "grid" } }
        attrs[:id] = id if id.present?
        super(attrs)
      end

      private

      def list? = layout.to_s == "list"

      def items = Array(sources).map { |source| source.to_h.with_indifferent_access }

      def display_domain(source) = source[:domain].presence || HREF.host_of(source[:url])

      def badge_domains = items.filter_map { |source| display_domain(source) }.first(3)

      def initial(domain) = domain.to_s[0].to_s.upcase

      def published(value)
        return nil if value.blank?
        date = value.respond_to?(:month) ? value : DateTime.parse(value.to_s)
        "#{month_name(date.month)} #{date.year}"
      rescue ArgumentError, TypeError, RangeError
        nil
      end

      def month_name(month)
        [ locale.to_s, locale.to_s.split("-").first ].compact.each do |code|
          next unless I18n.available_locales.map(&:to_s).include?(code)
          names = I18n.t("date.abbr_month_names", locale: code, default: nil)
          return names[month] if names.is_a?(Array) && names[month].present?
        end
        MONTHS[month - 1]
      end

      def meta_for(source) = [ source[:author], published(source[:published_at]) ].compact_blank.join(" · ")

      def trigger_button(wiring, &)
        attrs = Poetry::Core::HTML::Attributes.merged(
          { type: "button", class: TRIGGER }, wiring, { data: { slot: "#{SLOT}-trigger" } },
          (open ? { "data-panel-open" => "" } : {})
        )
        content_tag(:button, attrs.symbolize_keys, &)
      end

      def trigger_content
        parts = []
        domains = badge_domains
        if domains.any?
          badges = domains.map { |domain| element_tag(:span, initial(domain), class: BADGE, data: { slot: "#{SLOT}-badge" }) }
          parts << element_tag(:span, safe_join(badges), class: "flex -space-x-1", "aria-hidden": "true")
        end
        parts << element_tag(:span, "Sources")
        parts << element_tag(:span, items.length.to_s, class: "#{SURFACES::MONO} text-muted-foreground tabular-nums", data: { slot: "#{SLOT}-count" })
        parts << render(Poetry::Ui::Icon::Component.new(name: :"chevron-down", class: CHEVRON, "aria-hidden": "true", data: { slot: "#{SLOT}-chevron" }))
        safe_join(parts)
      end

      def panel
        wrapper = list? ? "flex flex-col pt-2.5" : "grid grid-cols-2 gap-2 pt-2.5"
        element_tag(:div, safe_join(items.map { |source| card(source) }), class: wrapper, data: { slot: "#{SLOT}-panel" })
      end

      def card(source)
        href = HREF.safe_href(source[:url])
        css = list? ? LIST_CARD : GRID_CARD
        if href
          content_tag(:a, safe_join([ card_content(source), element_tag(:span, "(opens in a new tab)", class: "sr-only") ]),
                      href: href, target: "_blank", rel: "noopener noreferrer", class: css,
                      data: { slot: "#{SLOT}-card", linked: "true" })
        else
          element_tag(:div, card_content(source), class: css, data: { slot: "#{SLOT}-card", linked: "false" })
        end
      end

      def glyph(domain)
        domain ? element_tag(:span, initial(domain), class: GLYPH, "aria-hidden": "true", data: { slot: "#{SLOT}-glyph" }) : nil
      end

      def details(source, meta)
        parts = []
        parts << element_tag(:span, source[:snippet], class: "text-muted-foreground line-clamp-2 text-xs leading-relaxed", data: { slot: "#{SLOT}-snippet" }) if source[:snippet].present?
        parts << element_tag(:span, meta, class: "text-muted-foreground truncate text-xs", data: { slot: "#{SLOT}-meta" }) if meta.present?
        safe_join(parts)
      end

      def domain_span(domain, extra)
        element_tag(:span, domain, class: "#{SURFACES::MONO} #{extra}", data: { slot: "#{SLOT}-domain" })
      end

      def card_content(source)
        domain = display_domain(source)
        meta = meta_for(source)
        list? ? list_content(source, domain, meta) : grid_content(source, domain, meta)
      end

      def list_content(source, domain, meta)
        head = [
          glyph(domain),
          element_tag(:span, source[:title], class: "text-foreground/90 min-w-0 flex-1 truncate text-[13.5px]", data: { slot: "#{SLOT}-title" }),
          (domain_span(domain, "text-muted-foreground max-w-[40%] min-w-0 truncate") if domain)
        ].compact
        parts = [ element_tag(:div, safe_join(head), class: "flex min-w-0 items-center gap-2.5") ]
        if source[:snippet].present? || meta.present?
          parts << element_tag(:div, details(source, meta), class: [ "flex min-w-0 flex-col gap-1", ("pl-6.5" if domain) ].compact.join(" "))
        end
        safe_join(parts)
      end

      def grid_content(source, domain, meta)
        parts = []
        if domain
          parts << element_tag(:div, safe_join([ glyph(domain), domain_span(domain, "text-muted-foreground truncate") ]), class: "flex items-center gap-1.5")
        end
        body = safe_join([
          element_tag(:span, source[:title], class: "text-foreground/90 line-clamp-2 text-[13px] leading-snug font-medium", data: { slot: "#{SLOT}-title" }),
          details(source, meta)
        ])
        parts << element_tag(:div, body, class: "flex min-w-0 flex-col gap-1")
        safe_join(parts)
      end
    end
  end
end
