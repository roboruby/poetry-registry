# frozen_string_literal: true

module Community
  module ReuiColorPicker
    # The colour picker's colour maths, for the server's render and for a
    # host: parse any CSS colour, convert between RGB, HSL, HSB and OKLCH,
    # write a colour in a format, map OKLCH into sRGB the way CSS Color 4
    # does, pick the text colour that reads on a background, and name a
    # colour for a screen reader. The controller's module
    # (controllers/community/reui_color_picker/color) is the same maths in
    # the browser.
    #
    # A colour keeps its channels in the space it was given or edited in,
    # so the hue of a grey and an OKLCH colour outside sRGB survive a round
    # trip: rgb runs 0 to 255; hsl and hsv take hue 0 to 360 and the rest
    # 0 to 100; oklch takes lightness 0 to 100, chroma 0 to 0.4 and hue 0
    # to 360. Alpha is 0 to 1.
    #
    # Adapted from ReUI's color-picker (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui.
    module Color
      # A parsed colour.
      Value = Data.define(:space, :channels, :alpha)

      FORMATS = %i[hex rgb hsl hsb oklch].freeze
      FORMAT_LABELS = { hex: "HEX", rgb: "RGB", hsl: "HSL", hsb: "HSB", oklch: "OKLCH" }.freeze
      SPACES = %i[rgb hsl hsv oklch].freeze
      CHANNELS = %i[hue saturation brightness lightness chroma red green blue alpha].freeze
      SPACE_CHANNELS = { rgb: %i[red green blue], hsl: %i[hue saturation lightness],
                         hsv: %i[hue saturation brightness], oklch: %i[lightness chroma hue] }.freeze
      # The space a channel belongs to when none is named.
      DEFAULT_SPACE = { hue: :hsv, saturation: :hsv, brightness: :hsv, lightness: :hsl, chroma: :oklch,
                        red: :rgb, green: :rgb, blue: :rgb, alpha: :rgb }.freeze
      # What the controls show while the value is empty: white, hue 0.
      EMPTY = Value.new(space: :hsv, channels: [ 0.0, 0.0, 100.0 ], alpha: 1.0)

      HEX_PATTERN = /\A#?(\h{3,4}|\h{6}|\h{8})\z/
      FUNCTION_PATTERN = /\A([a-z][a-z\d-]*)\(([\s\S]*)\)\z/
      NUMBER_PATTERN = /\A([+-]?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?)(%|deg|rad|grad|turn)?\z/

      # The 148 CSS named colours, each name then its hex.
      NAMED_COLORS = (
        "alicebluef0f8ff antiquewhitefaebd7 aqua00ffff aquamarine7fffd4 azuref0ffff beigef5f5dc bisqueffe4c4 " \
        "black000000 blanchedalmondffebcd blue0000ff blueviolet8a2be2 browna52a2a burlywooddeb887 " \
        "cadetblue5f9ea0 chartreuse7fff00 chocolated2691e coralff7f50 cornflowerblue6495ed cornsilkfff8dc " \
        "crimsondc143c cyan00ffff darkblue00008b darkcyan008b8b darkgoldenrodb8860b darkgraya9a9a9 " \
        "darkgreen006400 darkgreya9a9a9 darkkhakibdb76b darkmagenta8b008b darkolivegreen556b2f " \
        "darkorangeff8c00 darkorchid9932cc darkred8b0000 darksalmone9967a darkseagreen8fbc8f " \
        "darkslateblue483d8b darkslategray2f4f4f darkslategrey2f4f4f darkturquoise00ced1 darkviolet9400d3 " \
        "deeppinkff1493 deepskyblue00bfff dimgray696969 dimgrey696969 dodgerblue1e90ff firebrickb22222 " \
        "floralwhitefffaf0 forestgreen228b22 fuchsiaff00ff gainsborodcdcdc ghostwhitef8f8ff goldffd700 " \
        "goldenroddaa520 gray808080 green008000 greenyellowadff2f grey808080 honeydewf0fff0 hotpinkff69b4 " \
        "indianredcd5c5c indigo4b0082 ivoryfffff0 khakif0e68c lavendere6e6fa lavenderblushfff0f5 " \
        "lawngreen7cfc00 lemonchiffonfffacd lightblueadd8e6 lightcoralf08080 lightcyane0ffff " \
        "lightgoldenrodyellowfafad2 lightgrayd3d3d3 lightgreen90ee90 lightgreyd3d3d3 lightpinkffb6c1 " \
        "lightsalmonffa07a lightseagreen20b2aa lightskyblue87cefa lightslategray778899 lightslategrey778899 " \
        "lightsteelblueb0c4de lightyellowffffe0 lime00ff00 limegreen32cd32 linenfaf0e6 magentaff00ff " \
        "maroon800000 mediumaquamarine66cdaa mediumblue0000cd mediumorchidba55d3 mediumpurple9370db " \
        "mediumseagreen3cb371 mediumslateblue7b68ee mediumspringgreen00fa9a mediumturquoise48d1cc " \
        "mediumvioletredc71585 midnightblue191970 mintcreamf5fffa mistyroseffe4e1 moccasinffe4b5 " \
        "navajowhiteffdead navy000080 oldlacefdf5e6 olive808000 olivedrab6b8e23 orangeffa500 orangeredff4500 " \
        "orchidda70d6 palegoldenrodeee8aa palegreen98fb98 paleturquoiseafeeee palevioletreddb7093 " \
        "papayawhipffefd5 peachpuffffdab9 perucd853f pinkffc0cb plumdda0dd powderblueb0e0e6 purple800080 " \
        "rebeccapurple663399 redff0000 rosybrownbc8f8f royalblue4169e1 saddlebrown8b4513 salmonfa8072 " \
        "sandybrownf4a460 seagreen2e8b57 seashellfff5ee siennaa0522d silverc0c0c0 skyblue87ceeb " \
        "slateblue6a5acd slategray708090 slategrey708090 snowfffafa springgreen00ff7f steelblue4682b4 " \
        "tand2b48c teal008080 thistled8bfd8 tomatoff6347 turquoise40e0d0 violetee82ee wheatf5deb3 " \
        "whiteffffff whitesmokef5f5f5 yellowffff00 yellowgreen9acd32"
      ).split.to_h { |entry| [ entry[0...-6], entry[-6..] ] }.freeze

      # CSS Color 4's matrices: XYZ D65 to linear sRGB, and Bradford from
      # D50, the white of lab(), lch() and ProPhoto.
      XYZ_TO_SRGB = [
        [ 12_831.0 / 3959, -329.0 / 214, -1974.0 / 3959 ],
        [ -851_781.0 / 878_810, 1_648_619.0 / 878_810, 36_519.0 / 878_810 ],
        [ 705.0 / 12_673, -2585.0 / 12_673, 705.0 / 667 ]
      ].freeze
      D50_TO_D65 = [
        [ 0.955473421488075, -0.02309845494876471, 0.06325924320057072 ],
        [ -0.0283697093338637, 1.0099953980813041, 0.021041441191917323 ],
        [ 0.012314014864481998, -0.020507649298898964, 1.330365926242124 ]
      ].freeze

      # OKLCH hue boundaries, each the upper end of its name.
      HUE_NAMES = [ [ 15, "pink" ], [ 45, "red" ], [ 80, "orange" ], [ 120, "yellow" ], [ 135, "lime" ],
                    [ 165, "green" ], [ 205, "cyan" ], [ 250, "sky blue" ], [ 280, "blue" ], [ 300, "violet" ],
                    [ 320, "purple" ], [ 345, "magenta" ], [ 360, "pink" ] ].freeze

      # The relative luminance where light and dark text read about
      # equally well; light text must also reach 3:1.
      FOREGROUND_SWITCH = 0.36

      class << self
        # Reads a CSS colour: hex with 3, 4, 6 or 8 digits, # optional; the
        # 148 named colours and transparent; rgb(), hsl(), hwb(), lab(),
        # lch(), oklab(), oklch() and color() in CSS Color 4's RGB and XYZ
        # spaces, plus hsb() or hsv(); modern or comma syntax, with or
        # without alpha. A colour that can fall outside sRGB is kept as
        # OKLCH. Anything else, var() and currentColor included, is nil.
        #
        # @param input [String, nil]
        # @return [Value, nil]
        def parse(input)
          return unless input.is_a?(String)

          text = input.strip.downcase
          return if text.empty?
          return Value.new(space: :rgb, channels: [ 0.0, 0.0, 0.0 ], alpha: 0.0) if text == "transparent"

          if (hex = HEX_PATTERN.match(NAMED_COLORS[text] || text))
            return from_hex(hex[1])
          end

          call = FUNCTION_PATTERN.match(text) or return
          from_function(call[1].delete_suffix("a"), call[2])
        end

        # Writes a colour in a format: hex gains a fourth byte and the
        # others a "/ alpha" only when the colour is translucent; oklch
        # keeps channels outside sRGB, every other format maps the colour
        # into sRGB the way CSS does.
        #
        # @param color [Value]
        # @param format [Symbol, String] hex, rgb, hsl, hsb or oklch
        # @return [String]
        def write(color, format)
          alpha = color.alpha.clamp(0.0, 1.0)
          shown = fixed(alpha, 2)
          tail = shown == "1" ? "" : " / #{shown}"
          case format.to_sym
          when :hex, :rgb
            rgb = to_rgb(color).map { |channel| js_round(channel.clamp(0.0, 255.0)) }
            return "rgb(#{rgb.join(" ")}#{tail})" if format.to_sym == :rgb

            opacity = js_round(alpha * 255)
            bytes = opacity < 255 ? [ *rgb, opacity ] : rgb
            "##{bytes.map { |byte| byte.to_s(16).rjust(2, "0") }.join}"
          when :oklch
            l, c, h = to_space(color, :oklch)
            hue = fixed(wrap_hue(Float(fixed(h, 3))), 3)
            "oklch(#{fixed(l, 2)}% #{fixed([ 0.0, c ].max, 5)} #{hue}#{tail})"
          else
            h, s, third = to_space(color, format.to_sym == :hsl ? :hsl : :hsv)
            "#{format}(#{fixed(h, 1)} #{fixed(s, 1)}% #{fixed(third, 1)}%#{tail})"
          end
        end

        # What CSS paints: OKLCH as itself, so a wide-gamut screen shows it,
        # anything else as rgb().
        #
        # @param color [Value]
        # @return [String]
        def to_css(color) = write(color, color.space == :oklch ? :oklch : :rgb)

        # Whether a colour fits sRGB. Only OKLCH can reach past it.
        #
        # @param color [Value]
        # @return [Boolean]
        def in_srgb?(color) = color.space != :oklch || srgb_linear?(oklch_to_linear(color.channels))

        # The WCAG 2 contrast ratio, 1 to 21: a translucent foreground laid
        # over the background, a translucent background over white. nil
        # when either does not parse.
        #
        # @param foreground [String, Value]
        # @param background [String, Value]
        # @return [Float, nil]
        def contrast_ratio(foreground, background)
          front = foreground.is_a?(Value) ? foreground : parse(foreground)
          back = background.is_a?(Value) ? background : parse(background)
          return unless front && back

          base = over(back, [ 255.0, 255.0, 255.0 ])
          a = luminance(over(front, base))
          b = luminance(base)
          ([ a, b ].max + 0.05) / ([ a, b ].min + 0.05)
        end

        # The text colour that reads better on a background: light on a
        # dark one, dark on a light one; light text also has to reach 3:1.
        # A translucent background is laid over white. nil when it does
        # not parse.
        #
        # @param background [String, Value]
        # @param light [String]
        # @param dark [String]
        # @return [String, nil]
        def foreground(background, light: "#ffffff", dark: "#0a0a0a")
          color = background.is_a?(Value) ? background : parse(background)
          return unless color

          dark_enough = luminance(over(color, [ 255.0, 255.0, 255.0 ])) < FOREGROUND_SWITCH
          dark_enough && (contrast_ratio(light, color) || 0) >= 3 ? light : dark
        end

        # A rough English name for a screen reader: "dark vibrant blue",
        # "light gray".
        #
        # @param color [Value]
        # @return [String]
        def name(color)
          lightness, chroma, hue = to_space(color, :oklch)
          l = lightness / 100
          return grey_name(l) if chroma < 0.025

          name = HUE_NAMES.find { |(stop, _)| hue < stop }&.last || "pink"
          if l < 0.6 && hue >= 40 && hue < 100 then name = "brown"
          elsif l < 0.6 && hue >= 100 && hue < 135 then name = "olive"
          end
          tone = if chroma < 0.07 then "grayish " elsif chroma > 0.2 then "vibrant " else "" end
          shade = if l < 0.45 then "dark " elsif l > 0.82 then "light " else "" end
          "#{shade}#{tone}#{name}"
        end

        # A colour's channels in another space.
        #
        # @param color [Value]
        # @param space [Symbol] rgb, hsl, hsv or oklch
        # @return [Array<Float>]
        def to_space(color, space)
          from = color.space
          channels = color.channels
          return channels if from == space
          return hsv_to_hsl(channels) if from == :hsv && space == :hsl
          return hsl_to_hsv(channels) if from == :hsl && space == :hsv

          rgb = to_rgb(color)
          hue = from == :rgb ? 0.0 : channels[from == :oklch ? 2 : 0]
          case space
          when :rgb then rgb
          when :hsv then rgb_to_hsv(rgb, hue)
          when :hsl then hsv_to_hsl(rgb_to_hsv(rgb, hue))
          else rgb_to_oklch(rgb, hue)
          end
        end

        # A colour's RGB channels, 0 to 255, an OKLCH colour mapped into sRGB.
        #
        # @param color [Value]
        # @return [Array<Float>]
        def to_rgb(color)
          case color.space
          when :rgb then color.channels
          when :hsv then hsv_to_rgb(color.channels)
          when :hsl then hsv_to_rgb(hsl_to_hsv(color.channels))
          else oklch_to_rgb(color.channels)
          end
        end

        # The space a channel is read in: the one named, when it has the
        # channel, else the channel's own.
        #
        # @return [Symbol]
        def resolve_space(channel, space)
          channel = channel.to_sym
          space = space&.to_sym
          channel != :alpha && space && SPACE_CHANNELS.fetch(space, []).include?(channel) ? space : DEFAULT_SPACE.fetch(channel)
        end

        # A channel's top and its keyboard step.
        #
        # @return [Array(Float, Float)] max and step
        def channel_range(space, channel)
          case channel.to_sym
          when :alpha then [ 1.0, 0.01 ]
          when :hue then [ 360.0, 1.0 ]
          when :chroma then [ 0.4, 0.004 ]
          else [ space.to_sym == :rgb ? 255.0 : 100.0, 1.0 ]
          end
        end

        # One channel's value.
        #
        # @return [Float]
        def read_channel(color, space, channel)
          return color.alpha if channel.to_sym == :alpha

          to_space(color, space.to_sym)[SPACE_CHANNELS.fetch(space.to_sym).index(channel.to_sym)]
        end

        # Screen reader text for one channel: "210°, blue", "50%", "128".
        #
        # @return [String]
        def channel_value_text(color, space, channel)
          value = read_channel(color, space, channel)
          case channel.to_sym
          when :alpha then "#{js_round(value * 100)}%"
          when :chroma then fixed(value, 3)
          when :hue then "#{js_round(value)}°, #{name(color)}"
          else space.to_sym == :rgb ? js_round(value).to_s : "#{js_round(value)}%"
          end
        end

        # A field's text for one channel, or "hex" for its six digits.
        #
        # @return [String]
        def channel_text(color, space, channel)
          return write(color.with(alpha: 1.0), :hex)[1..].upcase if channel.to_sym == :hex
          return "#{js_round(color.alpha * 100)}%" if channel.to_sym == :alpha

          value = read_channel(color, space, channel)
          return fixed(value, 3) if channel.to_sym == :chroma

          space.to_sym == :oklch ? fixed(value, 1) : js_round(value).to_s
        end

        # The colours a slider's track runs through: the full spectrum for
        # hue, so a grey still shows where it would go, and sampled stops
        # elsewhere, since OKLCH and HSL lightness do not run straight in
        # sRGB. Alpha runs from the colour, clear, to the colour.
        #
        # @return [Array<String>]
        def track_stops(color, space, channel)
          space = space.to_sym
          channel = channel.to_sym
          opaque = color.with(alpha: 1.0)
          return [ to_css(opaque), to_css(opaque) ] if channel == :alpha

          base = opaque
          if channel == :hue
            base = if space == :oklch
                     with_channel(opaque, :oklch, :chroma, [ read_channel(opaque, :oklch, :chroma), 0.12 ].max)
            else
                     Value.new(space: :hsv, channels: [ 0.0, 100.0, 100.0 ], alpha: 1.0)
            end
          end
          count = stop_count(space, channel)
          max, = channel_range(space, channel)
          target = channel == :hue && space != :oklch ? :hsv : space
          Array.new(count) { |index| write(with_channel(base, target, channel, max * index / (count - 1)), :rgb) }
        end

        # How many stops a track has.
        #
        # @return [Integer]
        def stop_count(space, channel)
          return 2 if channel.to_sym == :alpha
          return 13 if channel.to_sym == :hue || space.to_sym == :oklch

          space.to_sym == :hsl && channel.to_sym == :lightness ? 3 : 2
        end

        # The colour with one channel set, in the given space.
        #
        # @return [Value]
        def with_channel(color, space, channel, value)
          return color.with(alpha: value.clamp(0.0, 1.0)) if channel.to_sym == :alpha

          channels = to_space(color, space.to_sym).dup
          channels[SPACE_CHANNELS.fetch(space.to_sym).index(channel.to_sym)] = value.to_f
          Value.new(space: space.to_sym, channels: channels, alpha: color.alpha)
        end

        # Trailing zeros dropped and never "-0", rounded as the browser's
        # toFixed rounds (the exact value, halves up).
        #
        # @return [String]
        def fixed(value, digits)
          rounded = Rational(value).round(digits, half: :up)
          return "0" if rounded.zero?

          text = Kernel.format("%.#{digits}f", rounded.to_f)
          text.include?(".") ? text.sub(/0+\z/, "").delete_suffix(".") : text
        end

        # JavaScript's Math.round: halves go up.
        #
        # @return [Integer]
        def js_round(number) = (number + 0.5).floor

        # A hue in 0 to 360.
        #
        # @return [Float]
        def wrap_hue(hue) = hue.to_f % 360

        private

        def grey_name(lightness)
          if lightness < 0.2 then "black"
          elsif lightness < 0.45 then "dark gray"
          elsif lightness < 0.75 then "gray"
          else lightness < 0.95 ? "light gray" : "white"
          end
        end

        def from_hex(digits)
          digits = digits.chars.map { |digit| digit * 2 }.join if digits.length <= 4
          bytes = digits.scan(/\h\h/).map { |pair| pair.to_i(16) }
          Value.new(space: :rgb, channels: bytes.first(3).map(&:to_f), alpha: bytes.length == 4 ? bytes[3] / 255.0 : 1.0)
        end

        def from_function(name, inside)
          main, slash, *rest = inside.split("/", -1)
          return if rest.any? || main.nil?

          parts = main.split(/[\s,]+/).reject(&:empty?)
          count = name == "color" ? 4 : 3
          alpha_token = slash ? slash.strip : (name == "color" ? nil : parts[3])
          return unless parts.length == count || (name != "color" && parts.length == 4 && slash.nil?)

          alpha = alpha_token.nil? ? 1.0 : read_number(alpha_token, 1)
          read = read_channels(name, parts.first(count))
          return if alpha.nil? || read.nil?

          space, channels = read
          return unless channels.all?(&:finite?)

          channels = channels.dup
          if space != :rgb
            index = space == :oklch ? 2 : 0
            channels[index] = wrap_hue(channels[index])
          end
          Value.new(space: space, channels: channels, alpha: alpha.clamp(0.0, 1.0))
        end

        # One CSS number: 100% is worth percent_of; angles only where allowed.
        def read_number(token, percent_of, angle = false)
          return 0.0 if token == "none"

          match = NUMBER_PATTERN.match(token) or return
          value = Float(match[1], exception: false) or return
          return unless value.finite?

          case match[2]
          when nil then value
          when "%" then angle ? nil : value * percent_of / 100.0
          else
            return unless angle

            case match[2]
            when "rad" then value * 180 / Math::PI
            when "grad" then value * 0.9
            when "turn" then value * 360
            else value
            end
          end
        end

        # The channels of one function, as [space, channels].
        def read_channels(name, parts)
          case name
          when "rgb"
            rgb = parts.map { |part| read_number(part, 255) }
            return if rgb.any?(&:nil?)

            [ :rgb, rgb.map { |value| value.clamp(0.0, 255.0) } ]
          when "hsl", "hsv", "hsb", "hwb" then read_hue_function(name, parts)
          when "oklch", "oklab" then read_ok(name, parts)
          when "lab", "lch" then read_lab(name, parts)
          when "color" then read_color_function(parts)
          end
        end

        def read_hue_function(name, parts)
          hue = read_number(parts[0], 1, true)
          first = read_number(parts[1], 100)
          second = read_number(parts[2], 100)
          return if hue.nil? || first.nil? || second.nil?

          x = first.clamp(0.0, 100.0)
          y = second.clamp(0.0, 100.0)
          return [ :hsl, [ hue, x, y ] ] if name == "hsl"
          return [ :hsv, [ hue, x, y ] ] unless name == "hwb"

          # hwb(): whiteness and blackness are HSB's saturation and
          # brightness read from the other end.
          total = x + y
          return [ :hsv, [ hue, 0.0, x / total * 100 ] ] if total >= 100

          brightness = 100 - y
          [ :hsv, [ hue, (1 - (x / brightness)) * 100, brightness ] ]
        end

        def read_ok(name, parts)
          lightness = read_number(parts[0], 1)
          second = read_number(parts[1], 0.4)
          third = name == "oklch" ? read_number(parts[2], 1, true) : read_number(parts[2], 0.4)
          return if lightness.nil? || second.nil? || third.nil?

          l = lightness.clamp(0.0, 1.0)
          return [ :oklch, [ l * 100, [ 0.0, second ].max, third ] ] if name == "oklch"

          [ :oklch, oklab_to_oklch([ l, second, third ]) ]
        end

        def read_lab(name, parts)
          lightness = read_number(parts[0], 100)
          second = read_number(parts[1], name == "lab" ? 125 : 150)
          third = name == "lch" ? read_number(parts[2], 1, true) : read_number(parts[2], 125)
          return if lightness.nil? || second.nil? || third.nil?

          l = lightness.clamp(0.0, 100.0)
          angle = third * Math::PI / 180
          a, b = name == "lab" ? [ second, third ] : [ [ 0.0, second ].max * Math.cos(angle), [ 0.0, second ].max * Math.sin(angle) ]
          [ :oklch, from_linear_srgb(multiply(d50_to_srgb, lab_to_xyz([ l, a, b ]))) ]
        end

        def read_color_function(parts)
          target = rgb_spaces[parts[0]]
          return unless target && parts.length == 4

          values = parts[1..].map { |part| read_number(part, 1) }
          return if values.any?(&:nil?)

          if parts[0] == "srgb" && values.all? { |value| value >= -1e-6 && value <= 1 + 1e-6 }
            return [ :rgb, values.map { |value| value.clamp(0.0, 1.0) * 255 } ]
          end

          linear = values.map { |value| target[:decode].call(value) }
          [ :oklch, from_linear_srgb(target[:to_srgb] ? multiply(target[:to_srgb], linear) : linear) ]
        end

        def multiply(matrix, vector) = matrix.map { |row| (row[0] * vector[0]) + (row[1] * vector[1]) + (row[2] * vector[2]) }

        def compose(outer, inner)
          outer.map { |row| (0..2).map { |column| (row[0] * inner[0][column]) + (row[1] * inner[1][column]) + (row[2] * inner[2][column]) } }
        end

        def d50_to_srgb = @d50_to_srgb ||= compose(XYZ_TO_SRGB, D50_TO_D65)

        # sRGB's curve, carried past 0 and 1 by symmetry, as color() allows.
        def decode_srgb(value)
          size = value.abs
          (value <=> 0) * (size <= 0.04045 ? size / 12.92 : ((size + 0.055) / 1.055)**2.4)
        end

        def rgb_spaces
          @rgb_spaces ||= {
            "srgb" => { decode: method(:decode_srgb), to_srgb: nil },
            "srgb-linear" => { decode: ->(value) { value }, to_srgb: nil },
            "display-p3" => { decode: method(:decode_srgb), to_srgb: compose(XYZ_TO_SRGB, [
              [ 0.4865709486482162, 0.26566769316909306, 0.1982172852343625 ],
              [ 0.2289745640697488, 0.6917385218365064, 0.079286914093745 ],
              [ 0.0, 0.04511338185890264, 1.043944368900976 ]
            ]) },
            "a98-rgb" => { decode: ->(value) { (value <=> 0) * (value.abs**(563.0 / 256)) }, to_srgb: compose(XYZ_TO_SRGB, [
              [ 573_536.0 / 994_567, 263_643.0 / 1_420_810, 187_206.0 / 994_567 ],
              [ 591_459.0 / 1_989_134, 6_239_551.0 / 9_945_670, 374_412.0 / 4_972_835 ],
              [ 53_769.0 / 1_989_134, 351_524.0 / 4_972_835, 4_929_758.0 / 4_972_835 ]
            ]) },
            "prophoto-rgb" => {
              decode: ->(value) { value.abs <= 16.0 / 512 ? value / 16 : (value <=> 0) * (value.abs**1.8) },
              to_srgb: compose(d50_to_srgb, [
                [ 0.7977666449006423, 0.13518129740053308, 0.0313477341283922 ],
                [ 0.2880748288194013, 0.711835234241873, 0.00008993693872564 ],
                [ 0.0, 0.0, 0.8251046025104602 ]
              ])
            },
            "rec2020" => {
              decode: lambda { |value|
                size = value.abs
                size < 0.018053968510807 * 4.5 ? value / 4.5 : (value <=> 0) * (((size + 0.09929682680944) / 1.09929682680944)**(1 / 0.45))
              },
              to_srgb: compose(XYZ_TO_SRGB, [
                [ 0.6369580483012914, 0.14461690358620832, 0.1688809751641721 ],
                [ 0.2627002120112671, 0.6779980715188708, 0.05930171646986196 ],
                [ 0.0, 0.028072693049087428, 1.060985057710791 ]
              ])
            },
            "xyz" => { decode: ->(value) { value }, to_srgb: XYZ_TO_SRGB },
            "xyz-d65" => { decode: ->(value) { value }, to_srgb: XYZ_TO_SRGB },
            "xyz-d50" => { decode: ->(value) { value }, to_srgb: d50_to_srgb }
          }
        end

        # CIE Lab, D50 white, to XYZ D50.
        def lab_to_xyz((lightness, a, b))
          kappa = 24_389.0 / 27
          epsilon = 216.0 / 24_389
          fy = (lightness + 16) / 116
          fx = (a / 500) + fy
          fz = fy - (b / 200)
          x = fx**3 > epsilon ? fx**3 : ((116 * fx) - 16) / kappa
          y = lightness > kappa * epsilon ? fy**3 : lightness / kappa
          z = fz**3 > epsilon ? fz**3 : ((116 * fz) - 16) / kappa
          [ x * (0.3457 / 0.3585), y, z * ((1 - 0.3457 - 0.3585) / 0.3585) ]
        end

        def from_linear_srgb(linear) = oklab_to_oklch(linear_to_oklab(linear))

        def rgb_to_hsv((red, green, blue), fallback_hue = 0.0)
          r = red / 255.0
          g = green / 255.0
          b = blue / 255.0
          max = [ r, g, b ].max
          delta = max - [ r, g, b ].min
          hue = fallback_hue
          if delta > 1e-9
            hue = if max == r then ((g - b) / delta).remainder(6)
            elsif max == g then ((b - r) / delta) + 2
            else ((r - g) / delta) + 4
            end
            hue = wrap_hue(hue * 60)
          end
          [ hue, max.zero? ? 0.0 : delta / max * 100, max * 100 ]
        end

        def hsv_to_rgb((hue, saturation, brightness))
          s = saturation / 100.0
          v = brightness / 100.0
          channel = lambda do |n|
            k = (n + (hue / 60.0)).remainder(6)
            (v - (v * s * [ 0, [ k, 4 - k, 1 ].min ].max)) * 255
          end
          [ channel.call(5), channel.call(3), channel.call(1) ]
        end

        # HSL and HSB share a hue, carried over as is, so a grey keeps it.
        def hsv_to_hsl((hue, saturation, brightness))
          s = saturation / 100.0
          v = brightness / 100.0
          l = v * (1 - (s / 2))
          sl = l.zero? || l == 1 ? 0.0 : (v - l) / [ l, 1 - l ].min
          [ hue, sl * 100, l * 100 ]
        end

        def hsl_to_hsv((hue, saturation, lightness))
          s = saturation / 100.0
          l = lightness / 100.0
          v = l + (s * [ l, 1 - l ].min)
          [ hue, v.zero? ? 0.0 : 2 * (1 - (l / v)) * 100, v * 100 ]
        end

        def to_linear(channel)
          c = channel / 255.0
          c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4
        end

        def from_linear(channel) = 255 * (channel <= 0.0031308 ? 12.92 * channel : (1.055 * (channel**(1 / 2.4))) - 0.055)

        # OKLab by Björn Ottosson, the matrices CSS Color 4 uses.
        def linear_to_oklab((r, g, b))
          l = Math.cbrt((0.4122214708 * r) + (0.5363325363 * g) + (0.0514459929 * b))
          m = Math.cbrt((0.2119034982 * r) + (0.6806995451 * g) + (0.1073969566 * b))
          s = Math.cbrt((0.0883024619 * r) + (0.2817188376 * g) + (0.6299787005 * b))
          [ (0.2104542553 * l) + (0.793617785 * m) - (0.0040720468 * s),
            (1.9779984951 * l) - (2.428592205 * m) + (0.4505937099 * s),
            (0.0259040371 * l) + (0.7827717662 * m) - (0.808675766 * s) ]
        end

        def oklab_to_oklch((lightness, a, b), fallback_hue = 0.0)
          chroma = Math.sqrt((a * a) + (b * b))
          hue = chroma < 1e-4 ? fallback_hue : wrap_hue(Math.atan2(b, a) * 180 / Math::PI)
          [ lightness * 100, chroma, hue ]
        end

        def rgb_to_oklch(rgb, fallback_hue = 0.0) = oklab_to_oklch(linear_to_oklab(rgb.map { |channel| to_linear(channel) }), fallback_hue)

        def oklch_to_linear((lightness, chroma, hue))
          angle = hue * Math::PI / 180
          big_l = lightness / 100.0
          a = chroma * Math.cos(angle)
          b = chroma * Math.sin(angle)
          l = (big_l + (0.3963377774 * a) + (0.2158037573 * b))**3
          m = (big_l - (0.1055613458 * a) - (0.0638541728 * b))**3
          s = (big_l - (0.0894841775 * a) - (1.291485548 * b))**3
          [ (4.0767416621 * l) - (3.3077115913 * m) + (0.2309699292 * s),
            (-1.2684380046 * l) + (2.6097574011 * m) - (0.3413193965 * s),
            (-0.0041960863 * l) - (0.7034186147 * m) + (1.707614701 * s) ]
        end

        def srgb_linear?(linear) = linear.all? { |channel| channel >= -1e-4 && channel <= 1 + 1e-4 }

        def clip_linear(linear) = linear.map { |channel| channel.clamp(0.0, 1.0) }

        # How far a clipped colour lands from the OKLCH it stands for.
        def clip_error(clipped, (lightness, chroma, hue))
          l, a, b = linear_to_oklab(clipped)
          angle = hue * Math::PI / 180
          Math.sqrt(((l - (lightness / 100.0))**2) + ((a - (chroma * Math.cos(angle)))**2) + ((b - (chroma * Math.sin(angle)))**2))
        end

        # CSS Color 4 gamut mapping: lower chroma at the same lightness and
        # hue until clipping the rest moves the colour less than a
        # just-noticeable difference (0.02 in OKLab), then clip.
        def oklch_to_rgb((lightness, chroma, hue))
          return [ 255.0, 255.0, 255.0 ] if lightness >= 100
          return [ 0.0, 0.0, 0.0 ] if lightness <= 0

          encode = ->(linear) { linear.map { |channel| from_linear(channel) } }
          target = [ lightness, [ 0.0, chroma ].max, hue ]
          origin = oklch_to_linear(target)
          return encode.call(clip_linear(origin)) if srgb_linear?(origin)

          clipped = clip_linear(origin)
          return encode.call(clipped) if clip_error(clipped, target) < 0.02

          low = 0.0
          high = target[1]
          low_in_gamut = true
          while high - low > 1e-4
            mid = (low + high) / 2
            current = [ lightness, mid, hue ]
            linear = oklch_to_linear(current)
            if low_in_gamut && srgb_linear?(linear)
              low = mid
              next
            end
            clipped = clip_linear(linear)
            error = clip_error(clipped, current)
            if error < 0.02
              break if 0.02 - error < 1e-4

              low_in_gamut = false
              low = mid
            else
              high = mid
            end
          end
          encode.call(clipped)
        end

        def luminance(rgb)
          r, g, b = rgb.map { |channel| to_linear(channel) }
          (0.2126 * r) + (0.7152 * g) + (0.0722 * b)
        end

        # A translucent colour composited onto an opaque one.
        def over(top, bottom)
          to_rgb(top).each_with_index.map { |channel, index| (channel * top.alpha) + (bottom[index] * (1 - top.alpha)) }
        end
      end
    end
  end
end
