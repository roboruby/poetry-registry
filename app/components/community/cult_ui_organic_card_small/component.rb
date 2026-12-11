# frozen_string_literal: true

module Community
  module CultUiOrganicCardSmall
    # A compact card that is one link: an image, a category and a date, a
    # title, and a band under them whose edge drops into a notch at the
    # bottom right, where an arrow sits. "Read more" sits on the band at
    # the left. While the pointer is over the card, or it has focus, the
    # notch fills to the band's bottom on a spring with no bounce, the
    # arrow steps 4px to the right, and the image grows a little where
    # hovering is possible. Pressing the card shrinks it a touch. It is all
    # CSS from the item's stylesheet, with no JavaScript; the server renders
    # the finished card.
    #
    # Adapted from cult-ui's organic-card-small (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The surface
    # is one custom property on the root, so the body and the band always
    # match. The text colours are the original's own, and the card is light
    # in both schemes.
    #
    # @example A card on the default surface
    #   <%= cult_ui_organic_card_small(href: "/blog/scaling", image: image_path("scaling.jpg"),
    #                                  image_alt: "A server room", category: "Engineering",
    #                                  date: "Apr 2, 2026", title: "Building scalable AI infrastructure") %>
    # @example A card on its own surface
    #   <%= cult_ui_organic_card_small(href: "/blog/scaling", image: image_path("scaling.jpg"),
    #                                  category: "Engineering", date: "Apr 2, 2026", title: "Scaling",
    #                                  surface_color: "#e8eef2") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_organic_card_small

      SURFACE = "#f0eee9"
      # The band's edge at rest, in its 670 x 111 box: full width along the
      # top, a rounded bottom-left corner, and a slope down into the notch
      # on the right. Hovering flattens the notch to the band's bottom (the
      # item's stylesheet).
      BAND_PATH = "M670 0H0V91C0 102.046 8.9543 111 20 111H518.641C526.216 111 533.14 106.721 536.529 99.9469L570.988 " \
                  "31.0531C574.377 24.2789 581.301 20 588.875 20H650C661.046 20 670 11.0457 670 0Z"

      AGENT_RULES = [
        "The whole card is one link to href:; put no other link or button in it.",
        "surface_color: is any CSS colour for the body and the band; the text colours are fixed dark stone, so pick a light surface.",
        "image: is the image address, image_alt: describes it; category:, date: and title: are plain text."
      ].freeze

      option :image, :string, doc: "The image address at the top of the card."
      option :image_alt, :string, default: "Card image", doc: "The image's description."
      option :category, :string, doc: "The small uppercase label before the date."
      option :date, :string, doc: "The date shown after the category, as written."
      option :title, :string, doc: "The heading, which also names the link."
      option :href, :string, default: "#", doc: "Where the card links to."
      option :surface_color, :string, default: SURFACE, doc: "The body's and the band's colour, any CSS colour."

      part "cult-ui-organic-card-small", "The card: one link; it carries the surface colour as a custom property",
           vars: { "--cult-ui-organic-card-small-surface" => "the body's and the band's colour (surface_color:)" }
      part "cult-ui-organic-card-small-shell", "The body and the band together"
      part "cult-ui-organic-card-small-body", "The surface holding the image and the words"
      part "cult-ui-organic-card-small-frame", "The box clipping the image"
      part "cult-ui-organic-card-small-image", "The image; it grows a little while the card is active"
      part "cult-ui-organic-card-small-meta", "The category and the date"
      part "cult-ui-organic-card-small-title", "The heading"
      part "cult-ui-organic-card-small-band", "The band under the body, its edge dropping into the notch"
      part "cult-ui-organic-card-small-band-path", "The band's shape; the notch fills while the card is active"
      part "cult-ui-organic-card-small-label", "The words on the band"
      part "cult-ui-organic-card-small-arrow", "The arrow in the notch; it steps right while the card is active"

      # The root: the link, named by its title, and the surface colour when
      # it is not the default.
      def root_attributes
        own = { "href" => href, "aria-labelledby" => title_id }
        own["style"] = "--cult-ui-organic-card-small-surface: #{surface_color}" if custom_surface?
        super(own)
      end

      # The title's id, which names the link.
      # @api private
      def title_id = @title_id ||= poetry_instance_id("cult-ui-organic-card-small-title")

      # The band: the surface's colour in the original's 670 x 111 box,
      # stretched to the card's width.
      # @api private
      def band
        path = element_tag(:path, "", **element_attributes(:band_path, { "d" => BAND_PATH }))
        element_tag(:svg, path, **element_attributes(:band, { "viewBox" => "0 0 670 111", "preserveAspectRatio" => "none",
                                                              "xmlns" => "http://www.w3.org/2000/svg",
                                                              "aria-hidden" => "true", "focusable" => "false" }))
      end

      # The arrow pointing right.
      # @api private
      def arrow = render(Poetry::Ui::Icon::Component.new(name: :"arrow-right", class: "h-5 w-5"))

      # The label on the band.
      # @api private
      def read_more = t("community.cult_ui_organic_card_small.read_more", default: "Read more")

      # The image's attributes.
      # @api private
      def image_attributes
        element_attributes(:image, { "src" => image, "alt" => image_alt.to_s, "width" => 670, "height" => 208,
                                     "loading" => "lazy", "decoding" => "async" })
      end

      private

      def custom_surface? = surface_color.present? && surface_color != SURFACE
    end
  end
end
