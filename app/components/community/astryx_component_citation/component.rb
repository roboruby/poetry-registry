# frozen_string_literal: true

module Community
  module AstryxComponentCitation
    # An inline reference to a source, as Astryx's Citation draws it. The
    # label variant (the default) is a pill: the source's title in 12/20
    # muted text on a 1px border, at most 15em wide with an ellipsis, with
    # an optional icon or image in a small circle at its start. The number
    # variant is Poetry's citation (its accessible name and its address
    # filtering) drawn as a 20px circle holding the number.
    #
    # A source with a url that the page may carry (http, https, mailto, tel
    # or one on the host) is a link to it that opens in a new tab, named
    # "Source 2: <title>"; any other is an inert span with the same name,
    # not in the tab order. The title is the visible text and the tooltip;
    # without one the number stands in for it.
    #
    # Adapted from Astryx's Citation (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Citation/Citation.tsx at v0.7.22.
    #
    # @example A label
    #   <%= astryx_component_citation(number: 1, source: { title: "React Documentation", url: "https://react.dev" }) %>
    # @example With an icon
    #   <%= astryx_component_citation(number: 2, source: { title: "GitHub", url: "https://github.com", icon: "code" }) %>
    # @example A number in a sentence
    #   <p>Components render on the server<%= astryx_component_citation(number: 1, variant: :number, source: { title: "Docs", url: "https://example.com" }) %>.</p>
    class Component < Poetry::Core::Component
      helper :astryx_component_citation

      AGENT_RULES = [
        "source: is a hash with title:, url:, src: (an image address the host serves) and icon: (a Lucide icon name); " \
        "number: is the source's number, as its list shows it.",
        "variant: :label (the default) is a titled pill; :number is a small numbered circle for inside a sentence.",
        "The component takes no content block; the visible text is source[:title]."
      ].freeze

      option :number, :integer, required: true, doc: "The source's number; it names the source, and is the number variant's text."
      option :source, ActiveModel::Type::Value.new, required: true,
                                                      doc: "A hash: title:, url:, src: (an image address) and icon: (a Lucide icon name; src wins " \
                                                           "over nothing, icon wins over src)."
      option :variant, :symbol, default: :label, doc: "label (the title in a pill) or number (a numbered circle)."

      part "astryx-component-citation", "The citation: a link (<a>) or an inert <span>; for the number variant a wrapper round Poetry's citation"
      part "astryx-component-citation-icon-wrap", "The circle at the label's start that holds the icon or image"
      part "astryx-component-citation-image", "The source's image inside the circle"
      part "astryx-component-citation-text", "The label's title, cut with an ellipsis"

      # The citation: a number or a label.
      # @api private
      def call
        number? ? number_mark : label_mark
      end

      private

      def number? = variant.to_s == "number"

      def fields = @fields ||= (source.respond_to?(:to_h) ? source.to_h : {}).transform_keys(&:to_sym)

      def title = fields[:title].presence || number.to_s

      # The address as the page may carry it, or nil.
      def address = @address ||= Poetry::Ui::Addresses.link(fields[:url])

      # "Source 2: Fulfilment guide".
      def name = t("poetry.citation.titled", number: number, title: title)

      # Poetry's citation under a wrapper that carries this item's slot.
      def number_mark
        extra = address ? { target: "_blank" } : { role: "group", "aria-label": name, title: title }
        mark = render(Poetry::Ui::Citation::Component.new(number: number, href: address, title: title, **extra))
        element_tag(:span, mark, **root_attributes("data-variant" => "number"))
      end

      # The pill: a link or an inert span, the icon circle, then the title.
      def label_mark
        attrs = { "data-variant" => "label", "aria-label" => name, "title" => title }
        attrs.merge!("href" => address, "target" => "_blank", "rel" => Poetry::Ui::Addresses::REL, "role" => "doc-noteref") if address
        attrs["role"] = "group" unless address
        attrs["data-interactive"] = "" if address
        element_tag(address ? :a : :span, safe_join([ icon_circle, element_tag(:span, title, **element_attributes(:text)) ].compact), **root_attributes(attrs))
      end

      # The decorative circle: an icon wins over an image address.
      def icon_circle
        glyph = fields[:icon].presence
        image = Poetry::Ui::Addresses.image(fields[:src])
        return unless glyph || image

        inner = if glyph
          render(Poetry::Ui::Icon::Component.new(name: glyph.to_sym, class: css(:glyph)))
        else
          element_tag(:img, "", **element_attributes(:image, { "src" => image, "alt" => "" }))
        end
        element_tag(:span, inner, **element_attributes(:icon_wrap, { "aria-hidden" => "true" }))
      end
    end
  end
end
