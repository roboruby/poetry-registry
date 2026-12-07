# frozen_string_literal: true

module Community
  module ReactAriaCssColorslider
    # A slider for one channel of a colour (hue, saturation, lightness,
    # brightness, alpha, red, green or blue): a label and the formatted
    # value over a track painted with that channel's whole range for the
    # rest of the colour, over a checkerboard that shows through where the
    # colour is transparent, and a round thumb filled with the current
    # colour. A hue slider paints the full spectrum and a vivid thumb
    # (full saturation and brightness) whatever the rest of the colour is;
    # only an alpha slider shows the colour's transparency. The thumb holds a visually hidden range input, the slider
    # assistive technology and forms see. The server renders the track, the
    # thumb and the value; the controller lets a pointer press or drag on
    # the track set the channel, steps it with the arrow, page, Home and End
    # keys, and dispatches change while it moves and change-end when it
    # settles.
    #
    # Adapted from React Aria's css-colorslider (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The thumb is the
    # react-aria-css-colorthumb item; the label is Poetry's.
    #
    # @example An alpha slider for a red
    #   <%= react_aria_css_colorslider(value: "#f00", channel: :alpha, label: "Red opacity", name: "alpha") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_colorslider

      CHANNELS = %i[hue saturation lightness brightness alpha red green blue].freeze
      SPACES = %i[hsl hsb rgb].freeze
      ORIENTATIONS = %i[horizontal vertical].freeze
      SPACE_CHANNELS = { hsl: %i[hue saturation lightness], hsb: %i[hue saturation brightness], rgb: %i[red green blue] }.freeze
      # [min, max, step, page step] per channel, as React Aria ranges them.
      RANGES = {
        hue: [ 0, 360, 1, 15 ], saturation: [ 0, 100, 1, 10 ], lightness: [ 0, 100, 1, 10 ],
        brightness: [ 0, 100, 1, 10 ], alpha: [ 0, 1, 0.01, 0.1 ],
        red: [ 0, 255, 1, 17 ], green: [ 0, 255, 1, 17 ], blue: [ 0, 255, 1, 17 ]
      }.freeze
      STOPS = 12
      COLOR = %r{\A\s*(hsb|hsl|rgb)a?\(\s*(-?[\d.]+)(?:deg)?[\s,]+([\d.]+)%?[\s,]+([\d.]+)%?(?:\s*[,/]\s*([\d.]+)(%?))?\s*\)\s*\z}i
      HEX = /\A\s*#(\h{3,4}|\h{6}|\h{8})\s*\z/

      AGENT_RULES = [
        "value: is the colour, as #rgb, #rgba, #rrggbb, #rrggbbaa, rgb(), hsl() or hsb(), alpha allowed; there is no default colour.",
        "channel: picks what the slider moves; color_space: (hsl, hsb, rgb) defaults to the value's own space when it has the channel.",
        "Listen for community--react-aria-css-colorslider:change and :change-end (detail { channel, value, color }) or submit name: with a form."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-colorslider" do
            register
            value :channel, from: :channel_name
            value :space, from: :space_name
            value :color, from: :color_values
            value :separator, from: :decimal_separator
            value :percent, from: :percent_format
          end
        end
        on :track do
          controller :"community--react-aria-css-colorslider" do
            target :track
            action :press, on: :pointerdown
            action :drag, on: :pointermove
            action :release, on: %i[pointerup pointercancel]
          end
        end
        on :thumb do
          controller :"community--react-aria-css-colorslider" do
            target :thumb
          end
        end
        on :output do
          controller :"community--react-aria-css-colorslider" do
            target :output
          end
        end
        on :input do
          controller :"community--react-aria-css-colorslider" do
            target :input
            action :key, on: :keydown
            action :entered, on: :input
          end
        end
      end

      option :value, :string, required: true, doc: "The colour: #rgb(a), #rrggbb(aa), rgb(), hsl() or hsb(), alpha allowed."
      option :channel, :symbol, default: :hue, doc: "The channel the slider moves: hue, saturation, lightness, brightness, alpha, red, green or blue."
      option :color_space, :symbol, doc: "hsl, hsb or rgb; defaults to the value's own space, or the one the channel belongs to."
      option :label, :string, doc: "The visible label; defaults to the channel's name."
      option :name, :string, doc: "The form name the channel's value submits under."
      option :orientation, :symbol, default: :horizontal, doc: "horizontal (label and value over the track) or vertical (a 200px track alone)."
      option :disabled, :boolean, default: false, doc: "Greys the track out and ignores the pointer and keys."

      validates :channel, inclusion: { in: CHANNELS }
      validates :orientation, inclusion: { in: ORIENTATIONS }
      validates :color_space, inclusion: { in: SPACES }, allow_nil: true
      validate :value_must_parse
      validate :channel_must_fit_space

      part "react-aria-css-colorslider", "The slider root: label, value and track"
      part "react-aria-css-colorslider-output", "The formatted channel value"
      part "react-aria-css-colorslider-track", "The channel's gradient over a checkerboard; holds the thumb"

      private

      def channel_name = channel.to_s
      def space_name = space.to_s
      def color_values = channels.map { _1.round(4) }

      def label_text = label.presence || t("community.react_aria_css_colorslider.#{channel}", default: channel.to_s.capitalize)

      def input_id = @input_id ||= poetry_instance_id("community-react-aria-css-colorslider")
      def label_id = "#{input_id}-label"

      def slider_attributes
        # A group named by the label, as the original's root is: the label
        # names the slider and the group around it (hidden when vertical,
        # it still names both).
        attrs = {
          "style" => "--react-aria-css-colorslider-position: #{position}%",
          "data-orientation" => orientation.to_s,
          "role" => "group",
          "aria-labelledby" => label_id
        }
        attrs["data-disabled"] = "true" if disabled
        root_attributes(attrs)
      end

      def input_attributes
        min, max, step, = RANGES[channel]
        {
          type: "range", id: input_id, min:, max:, step:, value: channel_value,
          name:, disabled:, class: css(:input),
          aria: { labelledby: label_id, valuetext: output_text, orientation: orientation.to_s },
          **stimulus_attributes_for(:input)
        }.compact
      end

      # The space the slider works in.
      def space
        @space ||= color_space || begin
          native = parsed[1]
          if channel == :alpha || SPACE_CHANNELS[native].include?(channel) then native
          elsif channel == :brightness then :hsb
          elsif %i[red green blue].include?(channel) then :rgb
          else :hsl
          end
        end
      end

      # The colour in the slider's space: three channels and alpha (0 to 1).
      def channels
        @channels ||= parsed[1] == space ? parsed[2] : from_rgb(*parsed[0], space)
      end

      def channel_index = channel == :alpha ? 3 : SPACE_CHANNELS[space].index(channel)

      def channel_value
        v = channels[channel_index]
        channel == :alpha ? v.round(2) : v.round
      end

      def position
        min, max, = RANGES[channel]
        ((channels[channel_index] - min) * 100.0 / (max - min)).clamp(0, 100).round(2)
      end

      # The value in the locale's number format, as the original formats
      # it through its locale: the hue to two decimals with a degree sign
      # (198.63°, 140°), the percentages and rgb channels whole. The
      # locale is the host's I18n one: its decimal separator (198,63° under
      # a German locale) and its percentage format (58 % there). The
      # controller writes the value the same way from the same two.
      def output_text
        v = channels[channel_index]
        case channel
        when :hue then "#{hue_text(v)}°"
        when :alpha then percent_text((v * 100).round)
        when :red, :green, :blue then v.round.to_s
        else percent_text(v.round)
        end
      end

      def hue_text(value)
        v = value.round(2)
        (v == v.to_i ? v.to_i.to_s : v.to_s).sub(".", decimal_separator)
      end

      def percent_text(number) = percent_format.sub("%n", number.to_s)

      # Read as Rails' number helpers read them: the precision format's
      # separator over the general one, and the percentage format.
      def decimal_separator
        @decimal_separator ||= I18n.t("number.precision.format.separator",
                                      default: I18n.t("number.format.separator", default: ".")).to_s
      end

      def percent_format = @percent_format ||= I18n.t("number.percentage.format.format", default: "%n%").to_s

      # The colour the track and the thumb are painted from, as the
      # original's display colour: a hue slider shows each hue at full
      # saturation and brightness, opaque, whatever the colour's other
      # channels are; an alpha slider shows the colour itself; any other
      # channel shows the colour without its transparency.
      def display_channels
        @display_channels ||= case channel
        when :hue then [ channels[0], 100.0, space == :hsb ? 100.0 : 50.0, 1.0 ]
        when :alpha then channels
        else [ *channels[0, 3], 1.0 ]
        end
      end

      def thumb_color = css_color(display_channels)

      def track_gradient
        min, max, = RANGES[channel]
        direction = orientation == :vertical ? "to top" : "to right"
        stops = (0..STOPS).map do |i|
          c = display_channels.dup
          c[channel_index] = min + ((max - min) * i / STOPS.to_f)
          css_color(c)
        end
        "linear-gradient(#{direction}, #{stops.join(', ')})"
      end

      def css_color(values)
        r, g, b = to_rgb(values, space).map { (_1 * 255).round }
        "rgb(#{r} #{g} #{b} / #{values[3].round(3)})"
      end

      # [[r, g, b, a] from 0 to 1, native space, [the native channels and alpha]].
      def parsed
        @parsed ||= begin
          text = value.to_s
          if (match = text.match(HEX))
            digits = match[1].size <= 4 ? match[1].chars.map { _1 * 2 }.join : match[1]
            parts = digits.scan(/../).map { _1.to_i(16) / 255.0 }
            rgba = [ *parts[0, 3], parts[3] || 1.0 ]
            [ rgba, :rgb, from_rgb(*rgba, :rgb) ]
          else
            kind, a, b, c, alpha, percent = text.match(COLOR).captures
            alpha = alpha ? alpha.to_f / (percent == "%" ? 100.0 : 1.0) : 1.0
            native = kind.downcase.to_sym
            rgb = native == :rgb ? [ a.to_f, b.to_f, c.to_f ].map { _1 / 255.0 } : to_rgb([ a.to_f, b.to_f, c.to_f ], native)
            alpha = alpha.clamp(0, 1)
            [ [ *rgb, alpha ], native, [ native == :rgb ? a.to_f : a.to_f % 360, b.to_f, c.to_f, alpha ] ]
          end
        end
      end

      # Channels in a space (hue 0-360, others 0-100, rgb 0-255) to r, g, b from 0 to 1.
      def to_rgb(values, in_space)
        a, b, c = values
        case in_space
        when :rgb then [ a, b, c ].map { _1 / 255.0 }
        when :hsl
          s = b / 100.0
          l = c / 100.0
          k = ->(n) { (n + (a / 30.0)) % 12 }
          f = ->(n) { l - (s * [ l, 1 - l ].min * [ -1, [ k.call(n) - 3, 9 - k.call(n), 1 ].min ].max) }
          [ f.call(0), f.call(8), f.call(4) ]
        else
          s = b / 100.0
          v = c / 100.0
          f = lambda do |n|
            k = (n + (a / 60.0)) % 6
            v - (v * s * [ [ k, 4 - k, 1 ].min, 0 ].max)
          end
          [ f.call(5), f.call(3), f.call(1) ]
        end
      end

      def from_rgb(r, g, b, alpha, in_space)
        return [ r * 255, g * 255, b * 255, alpha ] if in_space == :rgb

        max = [ r, g, b ].max
        min = [ r, g, b ].min
        delta = max - min
        h = if delta.zero? then 0
        elsif max == r then 60 * (((g - b) / delta) % 6)
        elsif max == g then 60 * (((b - r) / delta) + 2)
        else 60 * (((r - g) / delta) + 4)
        end
        if in_space == :hsb
          [ h, max.zero? ? 0 : delta / max * 100, max * 100, alpha ]
        else
          l = (max + min) / 2
          s = delta.zero? ? 0 : delta / (1 - (2 * l - 1).abs)
          [ h, s * 100, l * 100, alpha ]
        end
      end

      def value_must_parse
        return if value.to_s.match?(HEX) || value.to_s.match?(COLOR)

        errors.add(:value, "must be #rgb(a), #rrggbb(aa), rgb(), hsl() or hsb()")
      end

      def channel_must_fit_space
        return unless color_space && CHANNELS.include?(channel) && channel != :alpha
        return if SPACE_CHANNELS[color_space].include?(channel)

        errors.add(:channel, "is not a channel of #{color_space}")
      end
    end
  end
end
