# frozen_string_literal: true

module Community
  module ReactAriaCssColorarea
    # A two-dimensional colour picker: a square painted with every
    # saturation and brightness (or lightness) of one hue, and a thumb at
    # the value. Press or drag anywhere on the square to move the thumb; the
    # thumb holds two range inputs, saturation across and brightness or
    # lightness up, so arrows step by 1, Shift with an arrow and Page Up,
    # Page Down, Home and End step by 10. The server renders the thumb and
    # the background for the value; the controller moves them and
    # dispatches change while the value moves and change-end when it
    # settles.
    #
    # Adapted from React Aria's css-colorarea (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The thumb is the
    # react-aria-css-colorthumb item; the radius follows the theme.
    #
    # @example A saturation and brightness area for the brand colour
    #   <%= react_aria_css_colorarea(value: brand.color, x_name: "saturation", y_name: "brightness") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_colorarea

      SPACES = %i[hsb hsl].freeze
      COLOR = /\A\s*(hsb|hsl|rgb)a?\(\s*(-?[\d.]+)(?:deg)?[\s,]+([\d.]+)%?[\s,]+([\d.]+)%?(?:\s*[,\/]\s*[\d.]+%?)?\s*\)\s*\z/i
      HEX = /\A\s*#(\h{3}|\h{6})\s*\z/

      AGENT_RULES = [
        "value: is the colour, as #rgb, #rrggbb, rgb(), hsl() or hsb(); there is no default colour.",
        "Listen for community--react-aria-css-colorarea:change and :change-end; detail carries hue, x, y, value (in the area's space) and hex."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-colorarea" do
            register
            value :space, from: :space_name
            value :hue, from: :hue
            value :x, from: :x
            value :y, from: :y
            action :press, on: :pointerdown
            action :drag, on: :pointermove
            action :release, on: %i[pointerup pointercancel]
          end
        end
        on :thumb do
          controller :"community--react-aria-css-colorarea" do
            target :thumb
          end
        end
        on :x_input do
          controller :"community--react-aria-css-colorarea" do
            target :x_input
            action :key, on: :keydown
            action :input, on: :input
          end
        end
        on :y_input do
          controller :"community--react-aria-css-colorarea" do
            target :y_input
            action :key, on: :keydown
            action :input, on: :input
          end
        end
      end

      option :value, :string, required: true, doc: "The colour: #rgb, #rrggbb, rgb(), hsl() or hsb()."
      option :color_space, :symbol, default: :hsb, doc: "hsb (saturation by brightness) or hsl (saturation by lightness)."
      option :x_name, :string, doc: "The form name the saturation is submitted under (0 to 100)."
      option :y_name, :string, doc: "The form name the brightness or lightness is submitted under (0 to 100)."
      option :disabled, :boolean, default: false, doc: "Greys the area out and ignores the pointer and keys."

      validates :color_space, inclusion: { in: SPACES }
      validate :value_must_parse

      part "react-aria-css-colorarea", "The square the colour is painted on"

      private

      def space_name = color_space.to_s

      def hue = channels[0]
      def x = channels[1]
      def y = channels[2]

      def x_label = t("community.react_aria_css_colorarea.saturation", default: "Saturation")

      def y_label
        if color_space == :hsl
          t("community.react_aria_css_colorarea.lightness", default: "Lightness")
        else
          t("community.react_aria_css_colorarea.brightness", default: "Brightness")
        end
      end

      def value_text = "#{x_label} #{x.round}%, #{y_label} #{y.round}%"

      def area_attributes
        attrs = {
          "style" => "--react-aria-css-colorarea-hue: #{hue}; --react-aria-css-colorarea-x: #{x}%; " \
                     "--react-aria-css-colorarea-y: #{(100 - y).round(2)}%",
          "data-space" => space_name
        }
        attrs["data-disabled"] = "true" if disabled
        root_attributes(attrs)
      end

      def input_attributes(axis)
        {
          type: "range", min: 0, max: 100, step: 1, value: axis == :x ? x.round : y.round,
          name: axis == :x ? x_name : y_name, disabled: disabled, tabindex: (axis == :y ? -1 : nil),
          class: css(:input), "aria-label": axis == :x ? x_label : y_label,
          "aria-roledescription": t("community.react_aria_css_colorarea.roledescription", default: "2D slider"),
          "aria-valuetext": value_text, **stimulus_attributes_for(:"#{axis}_input")
        }.compact
      end

      # [hue, x, y]: the value in the area's space, x and y from 0 to 100.
      def channels
        @channels ||= begin
          h, s, v = to_hsb(value.to_s)
          if color_space == :hsl
            l = v * (1 - (s / 2.0))
            sl = l.zero? || l == 1 ? 0 : (v - l) / [ l, 1 - l ].min
            [ h, sl, l ]
          else
            [ h, s, v ]
          end.then { |(a, b, c)| [ a.round(2), (b * 100).round(2), (c * 100).round(2) ] }
        end
      end

      # The thumb's colour, as #rrggbb.
      def hex
        h, s, v = to_hsb(value.to_s)
        f = lambda do |n|
          k = (n + (h / 60.0)) % 6
          v - (v * s * [ [ k, 4 - k, 1 ].min, 0 ].max)
        end
        format("#%02x%02x%02x", *[ 5, 3, 1 ].map { |n| (f.call(n) * 255).round })
      end

      # Hue in degrees, saturation and brightness from 0 to 1.
      def to_hsb(text)
        if (match = text.match(HEX))
          digits = match[1].size == 3 ? match[1].chars.map { _1 * 2 }.join : match[1]
          return rgb_to_hsb(*digits.scan(/../).map { _1.to_i(16) / 255.0 })
        end

        kind, a, b, c = text.match(COLOR).captures
        a = a.to_f
        b = b.to_f
        c = c.to_f
        case kind.downcase
        when "rgb" then rgb_to_hsb(a / 255.0, b / 255.0, c / 255.0)
        when "hsb" then [ a % 360, b / 100.0, c / 100.0 ]
        else
          s = b / 100.0
          l = c / 100.0
          v = l + (s * [ l, 1 - l ].min)
          [ a % 360, v.zero? ? 0 : 2 * (1 - (l / v)), v ]
        end
      end

      def rgb_to_hsb(r, g, b)
        max = [ r, g, b ].max
        delta = max - [ r, g, b ].min
        h = if delta.zero? then 0
        elsif max == r then 60 * (((g - b) / delta) % 6)
        elsif max == g then 60 * (((b - r) / delta) + 2)
        else 60 * (((r - g) / delta) + 4)
        end
        [ h, max.zero? ? 0 : delta / max, max ]
      end

      def value_must_parse
        return if value.to_s.match?(HEX) || value.to_s.match?(COLOR)

        errors.add(:value, "must be #rgb, #rrggbb, rgb(), hsl() or hsb()")
      end
    end
  end
end
