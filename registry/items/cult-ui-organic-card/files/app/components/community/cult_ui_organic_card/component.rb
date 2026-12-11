# frozen_string_literal: true

module Community
  module CultUiOrganicCard
    # A marketing card with a curved notch cut into its bottom-right corner:
    # an image, an eyebrow, a title and a description on one surface, then a
    # band in the same colour whose edge drops into the notch, where the
    # footer's round arrow sits on the page behind. "Read more" sits on the
    # band to the left. While the pointer is over the card (or a keyboard
    # focuses it as a link) the notch's slope slides left by about 7% of
    # the card's width over 300ms and the arrow grows a little. The parts
    # fade in and rise one after another when the card appears. With href:
    # the whole card is a link, otherwise a plain block. It is all CSS from
    # the item's stylesheet, with no JavaScript; the server renders the
    # finished card.
    #
    # Adapted from cult-ui's organic-card (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a set of parts a page arranges by hand; this is one component with
    # slots that places them as the original's demo does. The surface is one
    # custom property on the root, so the body and the band always match.
    #
    # @example A linked card on a warm surface
    #   <%= cult_ui_organic_card(href: "/north", background_color: "#f0eee9",
    #                            src: image_path("north.jpg"), alt: "Abstract render") do |card| %>
    #     <% card.with_eyebrow { "Product update" } %>
    #     <% card.with_title { "North" } %>
    #     <% card.with_description { "Secure AI agents, search, and generative AI in one place." } %>
    #   <% end %>
    # @example Its own footer words and icon
    #   <%= cult_ui_organic_card(href: "/changelog") do |card| %>
    #     <% card.with_title { "Changelog" } %>
    #     <% card.with_footer_label { "See what shipped" } %>
    #     <% card.with_footer_icon { poetry_icon(name: :plus, class: "size-4") } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_organic_card

      TITLE_TAGS = %i[h1 h2 h3 h4 h5 h6].freeze
      SURFACE = "var(--card)"
      # The band's edge at rest, in its 670 x 111 box: full width along the
      # top, a rounded bottom-left corner, and a slope at x 518.6 to 589
      # down into the notch on the right. Hovering moves the slope to x 470
      # to 540 (the item's stylesheet).
      BAND_PATH = "M670 0H0V91C0 102.046 8.9543 111 20 111H518.641C526.216 111 533.14 106.721 536.529 99.9469L570.988 " \
                  "31.0531C574.377 24.2789 581.301 20 588.875 20H650C661.046 20 670 11.0457 670 0Z"

      AGENT_RULES = [
        "href: makes the whole card a link; without it the card is a plain block. Never put another link or button in the card.",
        "background_color: is any CSS colour for the surface and the band (the card token by default); keep text tokens readable on it.",
        "src: is the image at the top (alt: describes it); image_class: sets its height (h-[138px] sm:h-[168px] by default).",
        "with_eyebrow, with_title, with_description and the block fill the body in that order; with_footer_label " \
        "(Read more by default) and with_footer_icon (an arrow by default) sit on the band."
      ].freeze

      renders_one :eyebrow, doc: "The small uppercase line over the title (Product update)."
      renders_one :title, doc: "The heading (title_tag:, h3 by default)."
      renders_one :description, doc: "The muted paragraph under the title."
      renders_one :footer_label, doc: "The words on the band at the bottom-left; Read more by default."
      renders_one :footer_icon, doc: "The glyph in the round badge in the notch; an arrow pointing right by default."

      option :href, :string, doc: "Makes the whole card a link to this address; without it the card is a plain block."
      option :background_color, :string, default: SURFACE,
                                         doc: "The surface and the band's colour, any CSS colour; the card token by default."
      option :src, :string, doc: "The image at the top of the body; none without it."
      option :alt, :string, default: "", doc: "The image's description; blank when it is decoration."
      option :image_class, :string, doc: "Classes merged onto the image, for its height (h-[138px] sm:h-[168px] by default)."
      option :entrance, :boolean, default: true,
                                  doc: "The parts fade in and rise 150 to 400ms apart when the card appears; false shows them at rest."
      option :title_tag, :symbol, default: :h3, doc: "The title's heading element."

      validates :title_tag, inclusion: { in: TITLE_TAGS }

      part "cult-ui-organic-card", "The card: a link with href:, a block without; it clips the body and the band to its corners",
           vars: { "--cult-ui-organic-card-surface" => "the surface and the band's colour (background_color:)" },
           states: { "data-entrance" => { condition: "always - entrance:", values: %w[true false] } }
      part "cult-ui-organic-card-body", "The surface holding the image and the words"
      part "cult-ui-organic-card-text", "The column of the image, the eyebrow, the title, the description and the block"
      part "cult-ui-organic-card-image", "The image across the top"
      part "cult-ui-organic-card-eyebrow", "The small uppercase line"
      part "cult-ui-organic-card-title", "The heading"
      part "cult-ui-organic-card-description", "The muted paragraph"
      part "cult-ui-organic-card-band", "The band under the body, its edge dropping into the notch at the bottom-right"
      part "cult-ui-organic-card-band-path", "The band's shape; its slope slides left while the card is hovered"
      part "cult-ui-organic-card-footer", "The row over the band: the label at the left, the icon in the notch"
      part "cult-ui-organic-card-footer-label", "The words on the band"
      part "cult-ui-organic-card-footer-icon", "The round badge in the notch; it grows while the card is hovered"

      # The root: its address when it is a link, the surface colour when it
      # is not the card token, and whether the parts enter.
      def root_attributes
        own = { "data-entrance" => entrance.to_s }
        own["href"] = href if link?
        own["style"] = "--cult-ui-organic-card-surface: #{background_color}" if custom_surface?
        super(own)
      end

      # The root element: a link when href: is given.
      # @api private
      def root_tag = link? ? :a : :div

      # Whether the column over the band has anything to show.
      # @api private
      def text_parts? = src.present? || eyebrow? || title? || description? || content.present?

      # The image's attributes, its height merged with image_class:.
      # @api private
      def image_attributes
        element_attributes(:image, { "class" => css(:image, class: image_class), "src" => src, "alt" => alt.to_s,
                                     "width" => 670, "height" => 208, "loading" => "lazy", "decoding" => "async" })
      end

      # The band: the surface's colour in the original's 670 x 111 box,
      # stretched to the card's width.
      # @api private
      def band
        path = element_tag(:path, "", **element_attributes(:band_path, { "d" => BAND_PATH }))
        element_tag(:svg, path, **element_attributes(:band, { "viewBox" => "0 0 670 111", "preserveAspectRatio" => "none",
                                                              "xmlns" => "http://www.w3.org/2000/svg",
                                                              "aria-hidden" => "true", "focusable" => "false" }))
      end

      # The footer's words: the slot, or the original's Read more.
      # @api private
      def footer_label_text = footer_label? ? footer_label : t("community.cult_ui_organic_card.read_more", default: "Read more")

      # The footer's glyph: the slot, or an arrow pointing right.
      # @api private
      def footer_glyph = footer_icon? ? footer_icon : render(Poetry::Ui::Icon::Component.new(name: :"arrow-right", class: "size-4"))

      private

      def link? = href.present?

      def custom_surface? = background_color.present? && background_color != SURFACE
    end
  end
end
