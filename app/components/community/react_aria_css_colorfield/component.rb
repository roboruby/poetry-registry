# frozen_string_literal: true

module Community
  module ReactAriaCssColorfield
    # A text field for a hex colour: a label, Poetry's input, an optional
    # description and error, in React Aria's form measure. The server
    # renders the value normalised to #RRGGBB. In the browser the input
    # takes hex characters only, and on blur or Enter it parses what was
    # typed (#rgb or #rrggbb, the # optional) and writes it back as
    # #RRGGBB; text that is not a colour reverts to the last value, and an
    # empty field clears it. Arrow Up and Page Up add one to the colour's
    # hex number, Arrow Down and Page Down take one away, Home goes to
    # #000000 and End to #FFFFFF.
    #
    # With channel: the field edits one channel of the colour as a number,
    # as the original's channel mode does: the hue in degrees ("300°"),
    # saturation, lightness, brightness and alpha as percentages, red, green
    # and blue from 0 to 255, in color_space: (hsl, hsb or rgb; the
    # channel's own when absent). Typing takes the number (its unit
    # optional), blur or Enter clamps it to the channel's range and snaps it
    # to whole steps, the arrows step it by one, Home and End go to the ends
    # of the range; the rest of the colour stays as it was. name: then
    # submits the whole colour (#RRGGBB, or #RRGGBBAA when translucent)
    # through a hidden field, and the change event carries the colour and
    # the channel's number.
    #
    # Adapted from React Aria's css-colorfield (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The label, description and
    # error take the react-aria-css-form look.
    #
    # @example A brand colour field
    #   <%= react_aria_css_colorfield(label: "Brand colour", name: "brand[color]", value: "#7c3aed") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_colorfield

      HEX = /\A\s*#?(\h{3}|\h{6})\s*\z/
      # Channel mode also takes an alpha pair.
      HEX_ALPHA = /\A\s*#?(\h{3}|\h{6}|\h{8})\s*\z/

      CHANNELS = %i[hue saturation lightness brightness red green blue alpha].freeze
      SPACES = {
        hsl: %i[hue saturation lightness alpha], hsb: %i[hue saturation brightness alpha], rgb: %i[red green blue alpha]
      }.freeze

      AGENT_RULES = [
        "value: is a hex colour (#rgb or #rrggbb, the # optional); it renders as #RRGGBB.",
        "Listen for community--react-aria-css-colorfield:change; detail.value is the committed #RRGGBB, or an empty string when cleared.",
        "channel: (hue, saturation, lightness, brightness, red, green, blue or alpha) edits one channel as a number in color_space: (hsl, hsb or rgb); " \
        "value: stays the whole colour (#rrggbbaa allowed), detail.channel carries the number."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-colorfield" do
            register
            value :value, from: :hex
            value :channel, from: :channel_name
            value :color_space, from: :space_name
            value :name, from: :channel_field_name
          end
        end
        on :input do
          controller :"community--react-aria-css-colorfield" do
            target :input
            action :key, on: :keydown
            action :type, on: :input
            action :commit, on: :blur
          end
        end
      end

      option :label, :string, doc: "The visible label."
      option :name, :string, doc: "The form name the #RRGGBB text submits under."
      option :value, :string, doc: "The colour, #rgb or #rrggbb; empty renders an empty field."
      option :description, :string, doc: "Help text under the input."
      option :error, :string, doc: "The error line; marks the field invalid."
      option :placeholder, :string, doc: "Placeholder text for the empty input."
      option :disabled, :boolean, default: false, doc: "Disables the input."
      option :required, :boolean, default: false, doc: "Marks the input aria-required."
      option :field_id, :string, doc: "The input's DOM id; one is generated when absent."
      option :channel, :symbol,
                       doc: "Edits one channel as a number: hue, saturation, lightness, brightness, red, green, blue or alpha."
      option :color_space, :symbol, doc: "The channel's colour space: hsl, hsb or rgb; the channel's own when absent (hsl for hue and saturation)."

      validate :value_must_parse
      validate :channel_must_fit

      part "react-aria-css-colorfield", "The field: label, input, description and error"
      part "react-aria-css-colorfield-value", "Channel mode: the hidden field submitting the whole colour under name:"

      private

      def input_id = @input_id ||= field_id.presence || "#{poetry_instance_id("react-aria-css-colorfield")}-input"

      # The value as #RRGGBB (#RRGGBBAA in channel mode when translucent),
      # or "" when there is none.
      def hex
        match = value.to_s.match(channel ? HEX_ALPHA : HEX)
        return "" unless match

        digits = match[1].size == 3 ? match[1].chars.map { _1 * 2 }.join : match[1]
        digits = digits[0, 6] if digits.size == 8 && digits[6, 2].casecmp?("ff")
        "##{digits.upcase}"
      end

      def channel_name = channel&.to_s

      def space_name = (space&.to_s if channel)

      # The colour space the channel lives in.
      def space
        return unless channel
        return color_space if color_space

        SPACES.find { |_, channels| channels.include?(channel) }&.first
      end

      def channel_field_name = (name if channel)

      # The channel's number as the original shows it: the hue to two
      # decimals in degrees, percentages whole, red, green and blue whole.
      def channel_text
        return "" if hex.empty?

        number = channel_number
        case channel
        when :red, :green, :blue then number.round.to_s
        when :hue then "#{format("%g", number.round(2))}°"
        else "#{number.round}%"
        end
      end

      def channel_number
        digits = hex.delete("#")
        red, green, blue = digits.scan(/\h\h/).first(3).map { _1.to_i(16) }
        alpha = digits.size == 8 ? digits[6, 2].to_i(16) / 255.0 : 1.0
        case channel
        when :red then red
        when :green then green
        when :blue then blue
        when :alpha then alpha * 100
        else
          hue, saturation, third = space == :hsb ? to_hsb(red, green, blue) : to_hsl(red, green, blue)
          { hue:, saturation:, lightness: third, brightness: third }.fetch(channel)
        end
      end

      def hue_of(red, green, blue, max, delta)
        return 0.0 if delta.zero?

        hue = if max == red then ((green - blue) / delta) % 6
        elsif max == green then ((blue - red) / delta) + 2
        else ((red - green) / delta) + 4
        end
        (hue * 60).round(2) % 360
      end

      def to_hsl(*rgb)
        red, green, blue = rgb.map { _1 / 255.0 }
        max, min = [ red, green, blue ].max, [ red, green, blue ].min
        delta = max - min
        lightness = (max + min) / 2
        saturation = delta.zero? ? 0.0 : delta / (1 - (2 * lightness - 1).abs)
        [ hue_of(red, green, blue, max, delta), (saturation * 100).round(2), (lightness * 100).round(2) ]
      end

      def to_hsb(*rgb)
        red, green, blue = rgb.map { _1 / 255.0 }
        max, min = [ red, green, blue ].max, [ red, green, blue ].min
        delta = max - min
        saturation = max.zero? ? 0.0 : delta / max
        [ hue_of(red, green, blue, max, delta), (saturation * 100).round(2), (max * 100).round(2) ]
      end

      def field
        Poetry::Ui::Field::Component.new(id: input_id, label_text: label, hint: description,
                                         error:, required:, class: css(:field))
      end

      # Channel mode: the input shows the number; the colour submits
      # through the hidden field.
      def input_options(field_component)
        mode = channel ? { name: nil, value: channel_text, inputmode: "decimal" } : { name:, value: hex }
        {
          **mode, placeholder:, disabled:, invalid: error.present?,
          autocomplete: "off", spellcheck: "false", autocorrect: "off",
          class: css(:input), **field_component.control_attributes.transform_keys(&:to_sym),
          **stimulus_attributes_for(:input)
        }
      end

      def value_must_parse
        return if value.blank? || value.to_s.match?(channel ? HEX_ALPHA : HEX)

        errors.add(:value, channel ? "must be #rgb, #rrggbb or #rrggbbaa" : "must be #rgb or #rrggbb")
      end

      def channel_must_fit
        return unless channel || color_space

        errors.add(:channel, "must be one of #{CHANNELS.join(", ")}") unless CHANNELS.include?(channel)
        errors.add(:color_space, "must be one of #{SPACES.keys.join(", ")}") if color_space && !SPACES.key?(color_space)
        return unless CHANNELS.include?(channel) && SPACES.key?(space)

        errors.add(:channel, "is not a channel of #{space}") unless SPACES.fetch(space).include?(channel)
      end
    end
  end
end
