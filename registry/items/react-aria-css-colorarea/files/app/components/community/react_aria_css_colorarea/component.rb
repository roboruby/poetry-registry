# frozen_string_literal: true

module Community
  module ReactAriaCssColorarea
    # A two-dimensional colour picker: a square painted with every value of
    # two channels of a colour, the third held still, and a thumb at the
    # value. By default the channels are saturation across and brightness
    # (or lightness) up, over one hue; x_channel: and y_channel: put any two
    # channels of the colour space on the axes, as the original does: hue
    # against saturation, brightness or lightness in hsb and hsl, or two of
    # red, green and blue in rgb. Press or drag anywhere on the square to
    # move the thumb; the thumb holds two range inputs, one per axis, so
    # arrows step by 1 and Shift with an arrow and Page Up, Page Down, Home
    # and End step by a page (15 degrees of hue, 17 of red, green or blue,
    # 10 of the rest). A colour with alpha keeps it. The server renders the
    # thumb and the background for the value; the controller moves them and
    # dispatches change while the value moves and change-end when it
    # settles.
    #
    # Adapted from React Aria's css-colorarea (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The thumb is the
    # react-aria-css-colorthumb item; the radius follows the theme.
    #
    # @example A saturation and brightness area for the brand colour
    #   <%= react_aria_css_colorarea(value: brand.color, x_name: "saturation", y_name: "brightness") %>
    # @example Hue across, saturation up
    #   <%= react_aria_css_colorarea(value: "hsl(30, 100%, 50%)", color_space: :hsl, x_channel: :hue, y_channel: :saturation) %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_colorarea

      SPACES = %i[hsb hsl rgb].freeze
      CHANNELS = { hsb: %i[hue saturation brightness], hsl: %i[hue saturation lightness], rgb: %i[red green blue] }.freeze
      # The axes when none are named: saturation by brightness or lightness, red by green.
      AXES = { hsb: %i[saturation brightness], hsl: %i[saturation lightness], rgb: %i[red green] }.freeze
      COLOR = %r{\A\s*(hsb|hsl|rgb)a?\(\s*(-?[\d.]+)(?:deg)?[\s,]+([\d.]+)%?[\s,]+([\d.]+)%?(?:\s*[,/]\s*([\d.]+)(%?))?\s*\)\s*\z}i
      HEX = /\A\s*#(\h{3}|\h{6}|\h{8})\s*\z/
      # The full hue wheel: straight lines in RGB between these stops.
      SPECTRUM = "hsl(0 100% 50%), hsl(60 100% 50%), hsl(120 100% 50%), hsl(180 100% 50%), " \
                 "hsl(240 100% 50%), hsl(300 100% 50%), hsl(360 100% 50%)"

      AGENT_RULES = [
        "value: is the colour, as #rgb, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb() (with or without alpha); there is no default colour.",
        "x_channel: and y_channel: name two channels of color_space: (hsb, hsl or rgb); by default saturation by brightness or lightness, red by green.",
        "Listen for community--react-aria-css-colorarea:change and :change-end; detail carries x, y, each channel by name, alpha, value (in the area's space) and hex."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-colorarea" do
            register
            value :space, from: :space_name
            value :hue, from: :hue
            value :x, from: :x
            value :y, from: :y
            value :x_channel, from: :x_channel_name
            value :y_channel, from: :y_channel_name
            value :z, from: :z
            value :alpha, from: :alpha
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

      option :value, :string, required: true, doc: "The colour: #rgb, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb(), alpha optional."
      option :color_space, :symbol, default: :hsb, doc: "hsb, hsl or rgb: the space the axes' channels belong to."
      option :x_channel, :symbol, doc: "The channel across: hue, saturation, brightness or lightness, or red, green or blue in rgb."
      option :y_channel, :symbol, doc: "The channel up, from the same space as x_channel:."
      option :x_name, :string, doc: "The form name the x channel is submitted under."
      option :y_name, :string, doc: "The form name the y channel is submitted under."
      option :disabled, :boolean, default: false, doc: "Greys the area out and ignores the pointer and keys."

      validates :color_space, inclusion: { in: SPACES }
      validate :value_must_parse
      validate :channels_must_fit

      part "react-aria-css-colorarea", "The square the colour is painted on",
           states: { "data-space" => { condition: "always", values: SPACES.map(&:to_s) },
                     "data-x-channel" => "always - the channel across", "data-y-channel" => "always - the channel up" }

      private

      def space_name = color_space.to_s

      # [across, up]: the named channels, the default pair filling in.
      def axes
        @axes ||= begin
          across = x_channel || ([ *AXES.fetch(color_space), *CHANNELS.fetch(color_space) ] - [ y_channel ]).first
          up = y_channel || ([ AXES.fetch(color_space).last, *CHANNELS.fetch(color_space) ] - [ across ]).first
          [ across, up ]
        end
      end

      def x_axis = axes.first
      def y_axis = axes.last
      def z_axis = (CHANNELS.fetch(color_space) - axes).first

      def x_channel_name = x_axis.to_s
      def y_channel_name = y_axis.to_s

      # The default pair over a hue the stylesheet paints from --react-aria-css-colorarea-hue.
      def default_axes? = color_space != :rgb && [ x_axis, y_axis ] == AXES.fetch(color_space)

      def hue = values.fetch(:hue, 0)
      def x = values.fetch(x_axis)
      def y = values.fetch(y_axis)
      def z = values.fetch(z_axis)
      def alpha = values.fetch(:alpha)

      def max(channel) = { hue: 360, red: 255, green: 255, blue: 255 }.fetch(channel, 100)

      def channel_label(channel)
        t("community.react_aria_css_colorarea.#{channel}", default: channel.to_s.capitalize)
      end

      def x_label = channel_label(x_axis)
      def y_label = channel_label(y_axis)

      # A channel's number as the original reads it: 219°, 58%, 128.
      def channel_text(channel, number)
        case channel
        when :hue then "#{number.round}°"
        when :red, :green, :blue then number.round.to_s
        else "#{number.round}%"
        end
      end

      def value_text = "#{x_label} #{channel_text(x_axis, x)}, #{y_label} #{channel_text(y_axis, y)}"

      def area_attributes
        style = "--react-aria-css-colorarea-hue: #{hue}; --react-aria-css-colorarea-x: #{(x * 100.0 / max(x_axis)).round(2)}%; " \
                "--react-aria-css-colorarea-y: #{(100 - (y * 100.0 / max(y_axis))).round(2)}%"
        unless default_axes?
          image, blend = painted
          style += "; background: #{image}"
          style += "; background-blend-mode: #{blend}" if blend
        end
        attrs = { "style" => style, "data-space" => space_name, "data-x-channel" => x_channel_name, "data-y-channel" => y_channel_name }
        attrs["data-disabled"] = "true" if disabled
        root_attributes(attrs)
      end

      # The square's paint for any pair but the default: gradient layers
      # whose blend is the colour at each point, the third channel held at
      # z. [background, blend mode or nil].
      def painted
        direction = { x_axis => "to right", y_axis => "to top" }
        ramp = ->(channel, *stops) { "linear-gradient(#{direction.fetch(channel)}, #{stops.join(", ")})" }
        flat = ->(color) { "linear-gradient(#{color}, #{color})" }
        on_axis = ->(channel) { direction.key?(channel) }
        number = ->(n) { format("%g", n.round(4)) }

        case color_space
        when :rgb
          pure = { red: [ 255, 0, 0 ], green: [ 0, 255, 0 ], blue: [ 0, 0, 255 ] }
          held = pure.fetch(z_axis).map { (_1 * z / 255.0).round(2) }
          rgb = ->(parts) { "rgb(#{parts.map(&number).join(" ")})" }
          [ "#{ramp.(x_axis, "black", rgb.(pure.fetch(x_axis)))}, #{ramp.(y_axis, "black", rgb.(pure.fetch(y_axis)))}, #{rgb.(held)}", "screen" ]
        when :hsb
          saturation, brightness = values.fetch(:saturation) / 100.0, values.fetch(:brightness) / 100.0
          shade = on_axis.(:brightness) ? ramp.(:brightness, "black", "transparent") : flat.("rgb(0 0 0 / #{number.(1 - brightness)})")
          wash = on_axis.(:saturation) ? ramp.(:saturation, "white", "transparent") : flat.("rgb(255 255 255 / #{number.(1 - saturation)})")
          base = on_axis.(:hue) ? ramp.(:hue, SPECTRUM) : "hsl(#{number.(hue)} 100% 50%)"
          [ [ shade, wash, base ].join(", "), nil ]
        else
          saturation, lightness = values.fetch(:saturation) / 100.0, values.fetch(:lightness) / 100.0
          light = if on_axis.(:lightness) then ramp.(:lightness, "black", "transparent 50%", "transparent 50%", "white")
          elsif lightness < 0.5 then flat.("rgb(0 0 0 / #{number.(1 - (2 * lightness))})")
          else flat.("rgb(255 255 255 / #{number.((2 * lightness) - 1)})")
          end
          unless on_axis.(:hue)
            return [ "#{light}, #{ramp.(:saturation, "hsl(#{number.(hue)} 0% 50%)", "hsl(#{number.(hue)} 100% 50%)")}", nil ]
          end

          grey = if on_axis.(:lightness)
                   veil = number.(1 - saturation)
                   ramp.(:lightness, "rgb(0 0 0 / #{veil})", "rgb(255 255 255 / #{veil})")
          else
                   level = number.(lightness * 255)
                   ramp.(:saturation, "rgb(#{level} #{level} #{level})", "rgb(#{level} #{level} #{level} / 0)")
          end
          [ [ grey, light, ramp.(:hue, SPECTRUM) ].join(", "), nil ]
        end
      end

      def input_attributes(axis)
        channel = axis == :x ? x_axis : y_axis
        {
          type: "range", min: 0, max: max(channel), step: 1, value: (axis == :x ? x : y).round,
          name: axis == :x ? x_name : y_name, disabled: disabled, tabindex: (axis == :y ? -1 : nil),
          class: css(:input), "aria-label": channel_label(channel),
          "aria-roledescription": t("community.react_aria_css_colorarea.roledescription", default: "2D slider"),
          "aria-valuetext": value_text, **stimulus_attributes_for(:"#{axis}_input")
        }.compact
      end

      # The colour's channels in the area's space, hue in degrees, red,
      # green and blue from 0 to 255, the rest from 0 to 100, each to two
      # decimals; alpha from 0 to 1.
      def values
        @values ||= begin
          red, green, blue, opacity = rgba
          numbers = case color_space
          when :rgb then { red: red * 255, green: green * 255, blue: blue * 255 }
          when :hsl
                      h, s, l = rgb_to_hsl(red, green, blue)
                      { hue: h, saturation: s * 100, lightness: l * 100 }
          else
                      h, s, v = rgb_to_hsb(red, green, blue)
                      { hue: h, saturation: s * 100, brightness: v * 100 }
          end
          numbers.transform_values { _1.round(2) }.merge(alpha: opacity.round(2))
        end
      end

      # The thumb's colour, as #rrggbb, or #rrggbbaa when translucent.
      def hex
        red, green, blue, opacity = rgba
        pairs = [ red, green, blue ].map { (_1 * 255).round }
        pairs << (opacity * 255).round if opacity < 1
        "#" + pairs.map { format("%02x", _1) }.join
      end

      # Red, green and blue from 0 to 1, and alpha.
      def rgba
        @rgba ||= begin
          text = value.to_s
          if (match = text.match(HEX))
            digits = match[1].size == 3 ? match[1].chars.map { _1 * 2 }.join : match[1]
            pairs = digits.scan(/../).map { _1.to_i(16) / 255.0 }
            [ *pairs.first(3), pairs[3] || 1.0 ]
          else
            kind, a, b, c, opacity, percent = text.match(COLOR).captures
            a, b, c = [ a, b, c ].map(&:to_f)
            opacity = opacity ? opacity.to_f / (percent == "%" ? 100.0 : 1.0) : 1.0
            rgb = case kind.downcase
            when "rgb" then [ a / 255.0, b / 255.0, c / 255.0 ]
            when "hsb" then hsb_to_rgb(a % 360, b / 100.0, c / 100.0)
            else hsl_to_rgb(a % 360, b / 100.0, c / 100.0)
            end
            [ *rgb, opacity.clamp(0.0, 1.0) ]
          end
        end
      end

      def hsb_to_rgb(h, s, v)
        [ 5, 3, 1 ].map do |n|
          k = (n + (h / 60.0)) % 6
          v - (v * s * [ [ k, 4 - k, 1 ].min, 0 ].max)
        end
      end

      def hsl_to_rgb(h, s, l)
        a = s * [ l, 1 - l ].min
        [ 0, 8, 4 ].map do |n|
          k = (n + (h / 30.0)) % 12
          l - (a * [ [ k - 3, 9 - k, 1 ].min, -1 ].max)
        end
      end

      def hue_of(r, g, b, top, delta)
        return 0 if delta.zero?

        if top == r then 60 * (((g - b) / delta) % 6)
        elsif top == g then 60 * (((b - r) / delta) + 2)
        else 60 * (((r - g) / delta) + 4)
        end
      end

      def rgb_to_hsb(r, g, b)
        top = [ r, g, b ].max
        delta = top - [ r, g, b ].min
        [ hue_of(r, g, b, top, delta), top.zero? ? 0 : delta / top, top ]
      end

      def rgb_to_hsl(r, g, b)
        top = [ r, g, b ].max
        bottom = [ r, g, b ].min
        delta = top - bottom
        l = (top + bottom) / 2.0
        s = delta.zero? ? 0 : delta / (1 - ((2 * l) - 1).abs)
        [ hue_of(r, g, b, top, delta), s, l ]
      end

      def value_must_parse
        return if value.to_s.match?(HEX) || value.to_s.match?(COLOR)

        errors.add(:value, "must be #rgb, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb()")
      end

      def channels_must_fit
        return unless SPACES.include?(color_space)

        allowed = CHANNELS.fetch(color_space)
        { x_channel:, y_channel: }.each do |key, channel|
          errors.add(key, "must be one of #{allowed.join(", ")} in #{color_space}") if channel && !allowed.include?(channel)
        end
        errors.add(:y_channel, "must differ from x_channel") if x_channel && x_channel == y_channel
      end
    end
  end
end
