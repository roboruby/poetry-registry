# frozen_string_literal: true

module Community
  module CultUiCutoutCard
    # An image card whose corners look cut away: a strip at the media's
    # bottom-left corner (inset_label) and a badge at the card's top-right
    # corner (pin) each join the media with two curved corners, so the card's
    # surface seems to flow round them. Under the media the title, the
    # description, the block and the footer rise into place one after
    # another as the card fades in. While the pointer is over the card or
    # focus is inside it, the image zooms a little, the shadow deepens and
    # the action rises in at the bottom-right corner. All of it is CSS: the
    # server renders the finished card, and the entrance only gets there.
    # Under reduced motion (the visitor's setting, or data-motion="reduce" on
    # the html element, unless data-motion="full") the parts only fade in.
    #
    # Adapted from cult-ui's cutout-card (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a set of parts a page arranges by hand, the corners placed one by
    # one; this one is one component with slots that places them as the
    # original's demo does.
    #
    # @example A card with a strip, a pin, a byline and an action
    #   <%= cult_ui_cutout_card(src: image_path("alps.jpg"), alt: "Mountain landscape") do |card| %>
    #     <% card.with_inset_label { "Featured" } %>
    #     <% card.with_pin { "New" } %>
    #     <% card.with_title { "Alpine Adventures" } %>
    #     <% card.with_description { "Discover breathtaking mountain landscapes." } %>
    #     <% card.with_footer do %>
    #       <span>Sarah Chen</span><span>5 min read</span>
    #     <% end %>
    #     <% card.with_action do %>
    #       <%= poetry_button(href: "/trips/alps", class: "rounded-full") { "Read More" } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_cutout_card

      TITLE_TAGS = %i[h1 h2 h3 h4 h5 h6].freeze
      # The corner's curve, in a 200 x 200 box: the area between a quarter
      # curve and the box's bottom-right corner.
      CORNER_PATH = "M0 200C155.996 199.961 200.029 156.308 200 0V200H0Z"

      AGENT_RULES = [
        "src: is the image across the top (alt: describes it; blank for decoration); media_class: sets its height (h-72 by default).",
        "with_inset_label is a short word at the media's bottom-left corner (Featured), with_pin a short badge at the top-right (New).",
        "with_title, with_description, the block and with_footer fill the body in that order; the footer is a row " \
        "spread to both ends above a rule.",
        "with_action sits at the bottom-right corner and shows while the card is hovered or has focus inside; " \
        "reveal_on_hover: false shows it always. Put a button or a link in it."
      ].freeze

      renders_one :inset_label, doc: "The strip at the media's bottom-left corner: a short word in small capitals (Featured)."
      renders_one :pin, doc: "The badge at the card's top-right corner, in the primary colour (New)."
      renders_one :title, doc: "The heading under the media (title_tag:)."
      renders_one :description, doc: "The muted paragraph under the title."
      renders_one :footer, doc: "The bottom row above a rule, its children spread to both ends (a byline and a reading time)."
      renders_one :action,
                  doc: "The bottom-right corner's control (a button or a link): it rises in while the card is hovered " \
                       "or has focus inside, unless reveal_on_hover: false."

      option :src, :string, doc: "The image across the top of the card; the media is the muted colour without one."
      option :alt, :string, default: "", doc: "The image's description; blank when it is decoration."
      option :media_class, :string, doc: "Classes merged onto the media, for its height (h-72 by default)."
      option :overlay, :boolean, default: true, doc: "A wash of the page's background up from the media's bottom edge."
      option :reveal_on_hover, :boolean, default: true,
                                         doc: "Shows the action only while the card is hovered or has focus inside; " \
                                              "false shows it always."
      option :title_tag, :symbol, default: :h3, doc: "The title's heading element."

      validates :title_tag, inclusion: { in: TITLE_TAGS }

      part "cult-ui-cutout-card", "The card: its surface, border and shadow; the shadow deepens while hovered or focused within",
           vars: { "--cult-ui-cutout-card-shadow" => "the shadow at rest",
                   "--cult-ui-cutout-card-shadow-lit" => "the shadow while hovered or focused within" }
      part "cult-ui-cutout-card-media", "The box across the top that holds the image, the overlay, the strip and the pin"
      part "cult-ui-cutout-card-image", "The image, covering the media; it zooms while the card is hovered or focused within"
      part "cult-ui-cutout-card-overlay", "The wash of the background up from the media's bottom edge"
      part "cult-ui-cutout-card-inset-label", "The strip at the media's bottom-left corner"
      part "cult-ui-cutout-card-inset-label-text", "The strip's words"
      part "cult-ui-cutout-card-inset-label-corner", "One of the strip's two curved corners, in the card's colour"
      part "cult-ui-cutout-card-pin", "The badge at the card's top-right corner"
      part "cult-ui-cutout-card-pin-corner", "One of the pin's two curved corners, in the primary colour"
      part "cult-ui-cutout-card-content", "The body under the media; its children rise in one after another"
      part "cult-ui-cutout-card-title", "The heading"
      part "cult-ui-cutout-card-description", "The muted paragraph"
      part "cult-ui-cutout-card-body", "The block, between the description and the footer"
      part "cult-ui-cutout-card-footer", "The bottom row above a rule"
      part "cult-ui-cutout-card-action", "The bottom-right corner's control",
           states: { "data-reveal" => { condition: "always - reveal_on_hover:", values: %w[hover always] } }

      # Whether the body under the media has anything to show.
      # @api private
      def body_parts? = title? || description? || footer? || content.present?

      # The media's attributes: its classes merged with media_class:.
      # @api private
      def media_attributes = element_attributes(:media, { "class" => css(:media, class: media_class) })

      # The image's attributes, loaded when it comes near the window.
      # @api private
      def image_attributes
        element_attributes(:image, { "src" => src, "alt" => alt.to_s, "loading" => "lazy", "decoding" => "async" })
      end

      # The action's attributes: whether it waits for hover and focus.
      # @api private
      def action_attributes = element_attributes(:action, { "data-reveal" => reveal_on_hover ? "hover" : "always" })

      # One of the two curved corners that join a strip to the media: +part+
      # is :inset_label_corner (32px, the card's colour) or :pin_corner (24px,
      # the primary colour), +place+ names its position.
      # @api private
      def corner(part, place)
        size = part == :pin_corner ? 24 : 32
        attrs = { "class" => classnames(css(part), css(:"#{part}_#{place}")), "width" => size, "height" => size,
                  "viewBox" => "0 0 200 200", "xmlns" => "http://www.w3.org/2000/svg",
                  "aria-hidden" => "true", "focusable" => "false" }
        element_tag(:svg, element_tag(:path, "", "d" => CORNER_PATH, "fill" => "currentColor"), **element_attributes(part, attrs))
      end
    end
  end
end
