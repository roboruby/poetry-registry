# frozen_string_literal: true

module Community
  module CultUiOrganicButton
    # A link shaped as a pill with sculpted ends: four SVG end caps (a
    # rounded left, a wall stepping down, a wall stepping up, a rounded
    # right) around a label cell and an icon cell, all filled from one
    # surface colour. Hovering the link opens 8px of padding either side of
    # the icon over the speed, so the button grows, and turns the arrow 45
    # degrees at 1.1 times its size; a press shrinks it a little. It is all
    # CSS from the item's stylesheet, with no JavaScript.
    #
    # Adapted from cult-ui's organic-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The surface
    # and the label colour are two custom properties on the root, set by
    # variant_color: in the item's stylesheet.
    #
    # @example A link with the default arrow
    #   <%= cult_ui_organic_button(href: "/signup") { "Get started" } %>
    # @example A small secondary button with its own icon
    #   <%= cult_ui_organic_button(href: "/docs", size: :sm, variant_color: :secondary, label: "Docs") do |button| %>
    #     <% button.with_icon { poetry_icon(name: :"arrow-right") } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_organic_button

      SIZES = %i[sm md lg].freeze
      COLORS = %i[primary secondary dither toggle_off].freeze
      SPEEDS = %i[slow normal fast].freeze

      # The shapes of the four end caps, left to right, in their own boxes.
      CAPS = {
        rounded_left: [ "0 0 10 40", "M10 40V0H6C2.68629 0 0 2.68629 0 6V34C0 37.3137 2.68629 40 6 40H10Z" ],
        descending: [ "0 0 18 40", "M10.899 0H0V40H2C4.40603 40 6.55968 38.5075 7.4045 36.2547L17.4533 9.45786C19.1694 4.88161 15.7864 0 10.899 0Z" ],
        ascending: [ "0 0 18 40", "M7.101 40H18V0H16C13.594 0 11.4403 1.49249 10.5955 3.74532L0.546698 30.5421C-1.1694 35.1184 2.21356 40 7.101 40Z" ],
        rounded_right: [ "0 0 10 40", "M0 40V0H4C7.31371 0 10 2.68629 10 6V34C10 37.3137 7.31371 40 4 40H0Z" ]
      }.freeze

      AGENT_RULES = [
        "The text is label: or the block (label: wins when both are given). href: is the link; an external address opens in a new tab unless target: says otherwise.",
        "with_icon replaces the arrow. Colours come from variant_color: only; the fixed ones are the item's own and do not follow the theme."
      ].freeze

      renders_one :icon, doc: "Replaces the arrow in the icon cell; the size variant sizes its svg."

      option :label, :string, doc: "The button's text; the block is the text when this is blank."
      option :href, :string, doc: "The link address."
      option :variant_color, :symbol, default: :primary,
                                      doc: "primary (white on near-black), secondary (the secondary tokens), dither (cream on plum) or toggle_off (grey on white, dark in the dark scheme)."
      style :size, default: :md, variants: SIZES, doc: "sm 36px, md 44px or lg 56px high, the text and icon scaled with it."
      option :animation_speed, :symbol, default: :normal, doc: "How long the icon cell takes to open on hover: slow 500ms, normal 400ms or fast 300ms."
      option :target, :string, doc: "The link target; _blank for an external address and _self otherwise when not given."
      option :rel, :string, doc: "The link's rel; noopener noreferrer for an external address when not given."

      validates :variant_color, inclusion: { in: COLORS }
      validates :animation_speed, inclusion: { in: SPEEDS }

      part "cult-ui-organic-button", "The link: it carries the surface and label colours as custom properties",
           states: { "data-variant-color" => { condition: "always", values: %w[primary secondary dither toggle_off] },
                     "data-size" => { condition: "always", values: %w[sm md lg] },
                     "data-speed" => { condition: "always", values: %w[slow normal fast] } }
      part "cult-ui-organic-button-cap", "One of the four SVG end caps"
      part "cult-ui-organic-button-label", "The label's cell"
      part "cult-ui-organic-button-icon", "The icon's cell; it gains padding while the link is hovered"

      # The root: the link with its resolved target and rel.
      def root_attributes
        own = { "data-variant-color" => variant_color, "data-size" => size, "data-speed" => animation_speed,
                "target" => resolved_target }
        own["href"] = href if href.present?
        own["rel"] = resolved_rel if resolved_rel
        super(own)
      end

      # One end cap's svg.
      # @api private
      def cap(name, margin)
        box, d = CAPS.fetch(name)
        path = element_tag(:path, "", **{ "d" => d, "class" => css(:cap_path) })
        element_tag(:svg, path, **element_attributes(:cap, { "class" => css(:cap, class: margin), "viewBox" => box, "fill" => "none",
                                                             "preserveAspectRatio" => "xMidYMid meet", "xmlns" => "http://www.w3.org/2000/svg",
                                                             "aria-hidden" => "true", "focusable" => "false" }))
      end

      # The icon: the slot, or an arrow up and to the right.
      # @api private
      def glyph
        return icon if icon?

        render(Poetry::Ui::Icon::Component.new(name: :"arrow-up-right", class: css(:arrow)))
      end

      # The text: label:, else the block.
      # @api private
      def label_text = label.presence || content

      private

      def external? = href.to_s.start_with?("http://", "https://", "//")

      def resolved_target = target.presence || (external? ? "_blank" : "_self")

      def resolved_rel = rel.presence || (external? ? "noopener noreferrer" : nil)
    end
  end
end
