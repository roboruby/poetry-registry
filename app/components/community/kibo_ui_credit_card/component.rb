# frozen_string_literal: true

module Community
  module KiboUiCreditCard
    # A credit card drawn at the proportions of a real one (85.60 by 53.98),
    # with a front and a back face. With both faces the card sits on a
    # flipper that turns over when a pointer that can hover rests on the
    # card, when the flipper has keyboard focus, and on a tap where there is
    # no hover; a card with one face shows it flat. The faces take the
    # host's content: with_front and with_back hold it, and the block's
    # card gives the parts to lay out in them (holder, chip, logo,
    # provider_mark, mag_stripe, number, expiry, cvv), each placed by the
    # classes it is given. front_class: and back_class: dress the faces, a
    # background and a text colour. The text defaults to the page's
    # background colour, which reads on the faces' default fill (the
    # foreground at 90%) in both schemes.
    #
    # Adapted from Kibo UI's credit-card (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React
    # version is a CreditCard with CreditCardFlipper, CreditCardFront and
    # CreditCardBack inside it; here the card, its flipper and the faces are
    # one component, the faces its slots and the parts its helpers. The
    # Visa and American Express marks are drawn from
    # react-svg-credit-card-payment-icons (Apache-2.0), and are their
    # owners' trademarks.
    #
    # @example A card that turns over, on a Visa mark
    #   <%= kibo_ui_credit_card(front_class: "bg-sky-900 text-white", back_class: "bg-sky-900 text-white") do |card| %>
    #     <% card.with_front do %>
    #       <%= card.chip %>
    #       <%= card.provider_mark %>
    #       <%= card.holder("John R. Doe", class: "absolute bottom-0 left-0") %>
    #     <% end %>
    #     <% card.with_back do %>
    #       <%= card.mag_stripe %>
    #       <%= card.number("0123 4567 8901 2345", class: "absolute bottom-0 left-0") %>
    #       <div class="absolute top-1/2 flex -translate-y-1/2 gap-4">
    #         <%= card.expiry("01/24") %>
    #         <%= card.cvv("123") %>
    #       </div>
    #     <% end %>
    #   <% end %>
    # @example Only a back, flat on the page, with American Express
    #   <%= kibo_ui_credit_card(provider: :amex, back_class: "bg-lime-300 text-black") do |card| %>
    #     <% card.with_back do %>
    #       <%= card.mag_stripe %>
    #       <%= card.number("0123 4567 8901 2345", class: "absolute bottom-0 left-0") %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_credit_card

      PROVIDERS = Marks::ALL.keys.freeze

      AGENT_RULES = [
        "with_front and with_back hold each face's content; a card given both turns over, a card given one shows it flat.",
        "Lay the parts out through the block's card: holder, chip, logo, provider_mark, mag_stripe, number, expiry and " \
        "cvv; place them with absolute classes such as absolute bottom-0 left-0.",
        "front_class: and back_class: set a face's colours (a background and a text colour); the defaults are the " \
        "theme's foreground at 90% with the page's background colour as text.",
        "provider: picks the mark provider_mark draws (:visa, :amex, or nil for none); give provider_mark a block for " \
        "any other mark. The marks are their owners' trademarks."
      ].freeze

      use_stimulus do
        on :flipper do
          controller :"community--kibo-ui-credit-card" do
            register
            action :tap, on: :click
          end
        end
      end

      renders_one :front, doc: "The front face's content: the chip, a logo, the provider's mark and the holder's name."
      renders_one :back, doc: "The back face's content: the magnetic stripe, the number, the expiry and the security code."

      option :provider, :symbol, default: :visa,
                                 doc: "The mark provider_mark draws: :visa, :amex, or nil for none."
      option :front_class, :string, doc: "Classes for the front face, such as a background and a text colour."
      option :back_class, :string, doc: "Classes for the back face, such as a background and a text colour."

      validates :provider, inclusion: { in: PROVIDERS }, allow_nil: true

      part "kibo-ui-credit-card", "The card: a fixed-proportion box the faces fill",
           states: { "data-flippable" => "set when the card has both faces and so a flipper" }
      part "kibo-ui-credit-card-flipper", "The element that turns over, a focus stop, with both faces",
           states: { "data-flipped" => "set while a tap has turned the card over where there is no hover" }
      part "kibo-ui-credit-card-front", "The front face"
      part "kibo-ui-credit-card-back", "The back face"
      part "kibo-ui-credit-card-front-inner", "The front's content box, inside its margin"
      part "kibo-ui-credit-card-back-inner", "The back's content box, inside its margin"
      part "kibo-ui-credit-card-chip", "The chip, left and middle of the front"
      part "kibo-ui-credit-card-logo", "The issuer's logo, top right of the front"
      part "kibo-ui-credit-card-provider", "The provider's mark, bottom right of the front"
      part "kibo-ui-credit-card-holder", "The holder's name"
      part "kibo-ui-credit-card-mag-stripe", "The magnetic stripe across the back"
      part "kibo-ui-credit-card-number", "The card number"
      part "kibo-ui-credit-card-expiry", "The expiry date"
      part "kibo-ui-credit-card-cvv", "The security code"

      # The root: flippable when both faces are there.
      def root_attributes
        flippable? ? super("data-flippable" => "") : super
      end

      # The holder's name, in capitals.
      def holder(text = nil, **attrs, &block) = text_part(:holder, text, attrs, &block)

      # The card number, in a monospace face.
      def number(text = nil, **attrs, &block) = text_part(:number, text, attrs, &block)

      # The expiry date, in a monospace face.
      def expiry(text = nil, **attrs, &block) = text_part(:expiry, text, attrs, &block)

      # The security code, in a monospace face.
      def cvv(text = nil, **attrs, &block) = text_part(:cvv, text, attrs, &block)

      # The chip: the gold one, or the block's own.
      def chip(**attrs, &block)
        return element_tag(:div, helpers.capture(&block), **part_attributes(:chip, attrs)) if block

        shapes = helpers.safe_join([
          element_tag(:path, "", d: CHIP_BODY, fill: "url(##{chip_gradient_id})"),
          element_tag(:path, "", d: CHIP_LINES, fill: "currentColor"),
          element_tag(:defs, chip_gradient)
        ])
        element_tag(:svg, shapes, **part_attributes(:chip, attrs), viewBox: "0 0 110 92", "aria-hidden": "true")
      end

      # The issuer's logo, top right of the front: the block's SVG or image.
      def logo(**attrs, &block)
        element_tag(:div, helpers.capture(&block), **part_attributes(:logo, attrs))
      end

      # The provider's mark, bottom right of the front: the provider's own
      # (white through brightness-0 invert in the front's text colour unless
      # given classes) or the block's.
      def provider_mark(**attrs, &block)
        return element_tag(:div, helpers.capture(&block), **part_attributes(:provider, attrs)) if block
        return "".html_safe if provider.nil?

        mark = Marks::ALL.fetch(provider)
        shapes = helpers.safe_join(mark[:shapes].map { |shape| mark_shape(shape) })
        element_tag(:svg, shapes, **part_attributes(:provider, attrs), viewBox: Marks::VIEW_BOX, width: "40", height: "25.6",
                                                                        role: "img", "aria-label": mark[:title])
      end

      # The magnetic stripe: as wide as the card, through the back's margin.
      def mag_stripe(**attrs)
        element_tag(:div, "", **part_attributes(:mag_stripe, attrs))
      end

      private

      def flippable? = front? && back?

      # The faces drawn, in order, each with its content.
      def faces = flippable? ? %i[front back] : [ (:front if front?), (:back if back?) ].compact

      def face_content(part) = part == :front ? front : back

      # A face's margin box, inside its rounded edge.
      def inner_attributes(part) = element_attributes(:"#{part}_inner")

      # A card with both faces turns on a flipper; the back sits turned half
      # round on it.
      def face_attributes(part)
        extra = part == :front ? front_class : back_class
        flipped = part == :back && flippable?
        element_attributes(part, { "class" => classnames(css(part), (css(:back_flipped) if flipped), extra) })
      end

      def flipper_attributes
        element_attributes(:flipper, { "role" => "group", "tabindex" => "0",
                                      "aria-label" => t("community.kibo_ui_credit_card.flip", default: "Flip credit card") })
      end

      def text_part(part, text, attrs, &block)
        content = block ? helpers.capture(&block) : text
        element_tag(:p, content, **part_attributes(part, attrs))
      end

      # A part's attributes: its slot and classes, the host's classes merged over.
      def part_attributes(part, attrs)
        extra = attrs.delete(:class)
        element_attributes(part, attrs.merge("class" => classnames(css(part), extra)))
      end

      def mark_shape(shape)
        if shape[:tag] == :rect
          element_tag(:rect, "", width: shape[:width], height: shape[:height], fill: shape[:fill])
        else
          element_tag(:path, "", d: shape[:d], fill: shape[:fill])
        end
      end

      # The chip's gold, a gradient across it.
      def chip_gradient
        stops = helpers.safe_join([
          element_tag(:stop, "", "stop-color": "#EDE5A6"),
          element_tag(:stop, "", offset: "1", "stop-color": "#CFA255")
        ])
        element_tag(:linearGradient, stops, id: chip_gradient_id, gradientUnits: "userSpaceOnUse",
                                            x1: "1", y1: "46", x2: "112.7", y2: "78.12")
      end

      def chip_gradient_id = @chip_gradient_id ||= "#{poetry_instance_id("kibo-ui-credit-card")}-chip"

      CHIP_BODY = "M1 13A12 12 0 0 1 13 1h84a12 12 0 0 1 12 12v66a12 12 0 0 1-12 12H13A12 12 0 0 1 1 79V13Z"
      CHIP_LINES = "M108 71.5H83.65L70.53 60.87A21.41 21.41 0 0 1 56 67.47V90h41a11 11 0 0 0 11-11v-7.5ZM76.48 47a21.38 " \
                   "21.38 0 0 1-4.63 12.36l12.5 10.14H108V47H76.48ZM2 69.5h24.14l12.02-10.12A21.38 21.38 0 0 1 33.52 47H2v22.5Zm53" \
                   "-43c-5.85 0-11.1 2.57-14.68 6.66A19.4 19.4 0 0 0 35.5 46a19.4 19.4 0 0 0 4.82 12.84A19.43 19.43 0 0 0 55 65.5c5" \
                   ".85 0 11.1-2.57 14.68-6.66A19.4 19.4 0 0 0 74.5 46a19.4 19.4 0 0 0-4.82-12.84A19.43 19.43 0 0 0 55 26.5Zm16.85 " \
                   "6.14A21.38 21.38 0 0 1 76.48 45H108V22.5H84.35l-12.5 10.14ZM2 45h31.52a21.38 21.38 0 0 1 4.64-12.38L26.14 22.5" \
                   "H2V45Zm0 34a11 11 0 0 0 11 11h41V67.47a21.41 21.41 0 0 1-14.52-6.59L27.14 71.26l-.27.24H2V79Zm106-66A11 11 0 0 " \
                   "0 97 2H56v22.52c5.7.27 10.83 2.74 14.53 6.61L83.65 20.5H108V13ZM2 20.5h24.87l.27.24 12.34 10.38A21.41 21.41 0 0 " \
                   "1 54 24.52V2H13A11 11 0 0 0 2 13v7.5ZM110 79a13 13 0 0 1-13 13H13A13 13 0 0 1 0 79V13A13 13 0 0 1 13 0h84a13 13 " \
                   "0 0 1 13 13v66Z"
      private_constant :CHIP_BODY, :CHIP_LINES
    end
  end
end
