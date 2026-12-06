# frozen_string_literal: true

module Community
  module ReactAriaCssColorswatch
    # Names a colour in words as the original does: "cyan blue", "dark
    # vibrant magenta", "vibrant cyan blue, 50% transparent", "transparent".
    # The colour is read as sRGB, converted to OKLCH, and its hue, lightness
    # and chroma are named against the original's thresholds.
    #
    # Adapted from React Aria (Apache-2.0, Copyright 2020 Adobe),
    # https://github.com/adobe/react-spectrum: getColorName, getOklchHue and
    # the toOKLCH conversion with its matrices from
    # packages/react-stately/src/color/Color.ts, the transparent case from
    # packages/react-aria/src/color/useColorSwatch.ts, and the words from
    # packages/react-stately/intl/color/en-US.json.
    #
    # ColorName.for(color) returns nil for a colour it cannot read (the
    # original reads hex, rgb(), hsl() and hsb(); oklch() and named colours
    # are not read).
    module ColorName
      # Lightness threshold between orange and brown.
      ORANGE_LIGHTNESS_THRESHOLD = 0.68
      # Lightness threshold between pure yellow and "yellow green".
      YELLOW_GREEN_LIGHTNESS_THRESHOLD = 0.85
      # The maximum lightness considered to be "dark".
      MAX_DARK_LIGHTNESS = 0.55
      # The chroma threshold between gray and color.
      GRAY_THRESHOLD = 0.001
      OKLCH_HUES = [
        [ 0, "pink" ], [ 15, "red" ], [ 48, "orange" ], [ 94, "yellow" ], [ 135, "green" ],
        [ 175, "cyan" ], [ 264, "blue" ], [ 284, "purple" ], [ 320, "magenta" ], [ 349, "pink" ]
      ].freeze

      LIN_SRGB_TO_XYZ = [
        506_752 / 1_228_815.0, 87_881 / 245_763.0, 12_673 / 70_218.0,
        87_098 / 409_605.0, 175_762 / 245_763.0, 12_673 / 175_545.0,
        7_918 / 409_605.0, 87_881 / 737_289.0, 1_001_167 / 1_053_270.0
      ].freeze
      XYZ_TO_LMS = [
        0.819022437996703, 0.3619062600528904, -0.1288737815209879,
        0.0329836539323885, 0.9292868615863434, 0.0361446663506424,
        0.0481771893596242, 0.2642395317527308, 0.6335478284694309
      ].freeze
      LMS_TO_OKLAB = [
        0.210454268309314, 0.7936177747023054, -0.0040720430116193,
        1.9779985324311684, -2.42859224204858, 0.450593709617411,
        0.0259040424655478, 0.7827717124575296, -0.8086757549230774
      ].freeze

      NUMBER = /[-+]?(?:\d+(?:\.\d*)?|\.\d+)/
      HEX = /\A\s*#(\h{3,4}|\h{6}|\h{8})\s*\z/
      FUNCTION = /\A\s*(rgba?|hsla?|hsba?)\(\s*(.*?)\s*\)\s*\z/i

      module_function

      # The colour's name, or nil when the string is not a colour it reads.
      def for(color)
        rgba = parse(color.to_s)
        return unless rgba

        name(*rgba)
      end

      # r, g, b from 0 to 255 and alpha from 0 to 1.
      def name(red, green, blue, alpha = 1.0)
        return "transparent" if alpha.zero?

        l, c, h = oklch(red, green, blue)
        return "white" if l > 0.999
        return "black" if l < 0.001

        hue, l = oklch_hue(l, c, h)
        chroma = if c <= 0.1 && c >= GRAY_THRESHOLD then l >= 0.7 ? "pale" : "grayish"
        elsif c >= 0.15 then "vibrant"
        else ""
        end
        lightness = if l < 0.3 then "very dark"
        elsif l < MAX_DARK_LIGHTNESS then "dark"
        elsif l < 0.7 then ""
        elsif l < 0.85 then "light"
        else "very light"
        end
        text = "#{lightness} #{chroma} #{hue}"
        text += ", #{((1 - alpha).to_r * 100).round}% transparent" if alpha < 1
        text.gsub(/\s+/, " ").strip
      end

      def oklch_hue(l, c, h)
        return [ "gray", l ] if c < GRAY_THRESHOLD

        OKLCH_HUES.each_with_index do |(hue, hue_name), i|
          next_hue, next_name = OKLCH_HUES[i + 1] || [ 360, "pink" ]
          next unless h >= hue && h < next_hue

          # Split orange hue into brown/orange depending on lightness.
          if hue_name == "orange"
            if l < ORANGE_LIGHTNESS_THRESHOLD then hue_name = "brown"
            else l = l - ORANGE_LIGHTNESS_THRESHOLD + MAX_DARK_LIGHTNESS
            end
          end
          # If the hue is at least halfway to the next hue, add the next hue name as well.
          if h > hue + ((next_hue - hue) / 2.0) && hue_name != next_name
            hue_name = "#{hue_name} #{next_name}"
          elsif hue_name == "yellow" && l < YELLOW_GREEN_LIGHTNESS_THRESHOLD
            # Yellow shifts toward green at lower lightnesses.
            hue_name = "yellow green"
          end
          return [ hue_name, l ]
        end
        raise ArgumentError, "unexpected hue #{h}"
      end

      # https://www.w3.org/TR/css-color-4/#color-conversion-code
      def oklch(red, green, blue)
        linear = [ red, green, blue ].map { linear_component(_1 / 255.0) }
        x, y, z = multiply(LIN_SRGB_TO_XYZ, *linear)
        lms = multiply(XYZ_TO_LMS, x, y, z).map { Math.cbrt(_1) }
        l, a, b = multiply(LMS_TO_OKLAB, *lms)
        hue = Math.atan2(b, a) * 180 / Math::PI
        [ l, Math.sqrt((a**2) + (b**2)), hue >= 0 ? hue : hue + 360 ]
      end

      def linear_component(value)
        sign = value.negative? ? -1 : 1
        abs = value.abs
        return value / 12.92 if abs <= 0.04045

        sign * (((abs + 0.055) / 1.055)**2.4)
      end

      def multiply(m, x, y, z)
        [ (m[0] * x) + (m[1] * y) + (m[2] * z), (m[3] * x) + (m[4] * y) + (m[5] * z), (m[6] * x) + (m[7] * y) + (m[8] * z) ]
      end

      # [r, g, b (0 to 255), alpha (0 to 1)] from hex, rgb(), hsl(), hsb() or
      # transparent; hsl and hsb channels become whole rgb values, as the
      # original's conversion rounds them.
      def parse(text)
        return [ 0, 0, 0, 0.0 ] if text.strip.casecmp?("transparent")

        if (match = text.match(HEX))
          digits = match[1].size <= 4 ? match[1].chars.map { _1 * 2 }.join : match[1]
          parts = digits.scan(/../).map { _1.to_i(16) }
          return [ *parts[0, 3], parts[3] ? parts[3] / 255.0 : 1.0 ]
        end
        match = text.match(FUNCTION) or return
        values = match[2].split(%r{\s*[,/]\s*|\s+})
        return unless [ 3, 4 ].include?(values.size) && values.all? { _1.match?(/\A#{NUMBER}(?:%|deg)?\z/o) }

        alpha = values[3] ? fraction(values[3]) : 1.0
        kind = match[1].downcase[0, 3]
        a, b, c = values[0, 3]
        if kind == "rgb"
          [ *[ a, b, c ].map { channel(_1) }, alpha ]
        else
          [ *to_rgb(kind, a.to_f, (b.to_f / 100).clamp(0.0, 1.0), (c.to_f / 100).clamp(0.0, 1.0)), alpha ]
        end
      end

      def channel(text) = (text.end_with?("%") ? text.to_f * 2.55 : text.to_f).clamp(0, 255)

      def fraction(text) = (text.end_with?("%") ? text.to_f / 100 : text.to_f).clamp(0.0, 1.0)

      def to_rgb(kind, hue, saturation, third)
        if kind == "hsl"
          a = saturation * [ third, 1 - third ].min
          f = lambda do |n|
            k = (n + (hue / 30.0)) % 12
            third - (a * [ [ k - 3, 9 - k, 1 ].min, -1 ].max)
          end
          [ f.call(0), f.call(8), f.call(4) ]
        else
          f = lambda do |n|
            k = (n + (hue / 60.0)) % 6
            third - (saturation * third * [ [ k, 4 - k, 1 ].min, 0 ].max)
          end
          [ f.call(5), f.call(3), f.call(1) ]
        end.map { (_1 * 255).round }
      end
    end
  end
end
