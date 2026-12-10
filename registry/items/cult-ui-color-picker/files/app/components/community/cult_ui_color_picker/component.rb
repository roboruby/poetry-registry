# frozen_string_literal: true

module Community
  module CultUiColorPicker
    # A colour picker behind an outline trigger that shows a round swatch
    # and the colour's text. Its popover holds a saturation and lightness
    # plane over the hue (a click there sets both), a hue slider on a
    # rainbow track, a text field that takes #RRGGBB or hsl(h, s%, l%)
    # beside a swatch, and twelve preset colours, the current one checked.
    # The server renders the given colour; the controller follows each
    # change at once, keeps a hidden input current (name:) and dispatches
    # a change event with the colour as hsl(h, s%, l%).
    #
    # Adapted from cult-ui's color-picker (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original's onChange callback is an event here, and a hidden input
    # when name: is given.
    #
    # @example A picker for a form's accent colour
    #   <%= cult_ui_color_picker(value: "#007AFF", name: "theme[accent]") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_color_picker

      IDENTIFIER = "community--cult-ui-color-picker"
      # The original's presets, in its order.
      PRESETS = %w[#FF3B30 #FF9500 #FFCC00 #4CD964 #5AC8FA #007AFF #5856D6 #FF2D55 #8E8E93 #EFEFF4 #E5E5EA #D1D1D6].freeze
      NUMBER = /\d+(?:\.\d+)?/
      HEX = /\A#?(\h{2})(\h{2})(\h{2})\z/
      # What may go into a style property: a colour's characters, never a
      # declaration's end or a quote.
      SAFE_COLOR = %r{\A[#\w\s(),.%/+-]+\z}

      AGENT_RULES = [
        "value: takes #RRGGBB, hsl(h, s%, l%) (spaces work: hsl(240 10% 3.9%)) or any CSS colour; " \
        "hex shows upper-case and hsl rounded to whole numbers, as the trigger's text.",
        "Listen for community--cult-ui-color-picker:change (detail.value as hsl(h.0, s.0%, l.0%), detail.hex), " \
        "or pass name: and a hidden input carries the same hsl text in a host form.",
        "The plane takes clicks only, and the text field applies a full #RRGGBB or hsl(h, s%, l%) as it is typed."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :color, from: :color_text
            action :opened, on: "poetry:popover:open"
          end
        end
      end

      option :value, :string, default: "#000000",
                              doc: "The colour: #RRGGBB, hsl(h, s%, l%) or another CSS colour."
      option :name, :string, doc: "When given, a hidden input of this name carries the colour as hsl(h, s%, l%)."
      option :label, :string, default: "Color", doc: "The text field's label, read by screen readers, and the panel's name."
      option :placeholder, :string, default: "#RRGGBB or hsl(h, s%, l%)", doc: "The text field's placeholder."
      option :hue_label, :string, default: "Hue", doc: "The hue slider's accessible name."
      option :presets_label, :string, default: "Presets", doc: "The preset group's accessible name."

      part "cult-ui-color-picker", "The root around the trigger, the popover and the hidden input"
      part "cult-ui-color-picker-swatch", "A round or square swatch painted with the colour"
      part "cult-ui-color-picker-text", "The trigger's text: the colour, cut to 20 characters"
      part "cult-ui-color-picker-body", "The panel's column: plane, hue, field and presets"
      part "cult-ui-color-picker-plane", "The saturation and lightness plane over the hue"
      part "cult-ui-color-picker-handle", "The plane's round handle at s% and 100 - l%"
      part "cult-ui-color-picker-hue", "The hue slider on its rainbow track"
      part "cult-ui-color-picker-field", "The text field and its swatch"
      part "cult-ui-color-picker-presets", "The six-column grid of preset colours"

      # The root carries the colour for the trigger's swatch.
      def root_attributes
        super("style" => style_vars)
      end

      # The colour's text as the trigger and the field show it.
      # @api private
      def color_text = state[:text]

      # The colour's text cut to 20 characters, as the original's trigger does.
      # @api private
      def trigger_text
        text = color_text
        text.length <= 20 ? text : "#{text[0, 17]}..."
      end

      # The hue the slider starts at.
      # @api private
      def hue = js_number(state[:h])

      # The colour as the change event and the hidden input carry it.
      # @api private
      def emitted_value
        h, s, l = state.values_at(:h, :s, :l)
        "hsl(#{format("%.1f", h)}, #{format("%.1f", s)}%, #{format("%.1f", l)}%)"
      end

      # The custom properties the swatches, the plane and the handle read.
      # @api private
      def style_vars
        h, s, l = state.values_at(:h, :s, :l)
        vars = [ "--cult-ui-color-picker-hue: #{js_number(h)}", "--cult-ui-color-picker-saturation: #{js_number(s)}%",
                "--cult-ui-color-picker-lightness: #{js_number(l)}%" ]
        vars << "--cult-ui-color-picker-color: #{color_text}" if color_text.match?(SAFE_COLOR)
        vars.join("; ")
      end

      # Whether a preset is the current colour.
      # @api private
      def current?(preset) = preset == color_text

      # The text field's id, asked for once.
      # @api private
      def input_id = @input_id ||= poetry_instance_id("cult-ui-color-picker-input")

      # The hidden input, when name: is given.
      # @api private
      def hidden_field
        return if name.blank?

        hidden_field_tag(name, emitted_value, id: nil, "data-cult-ui-color-picker-field": "")
      end

      private

      # The original's handleColorChange: the normalized text and its hue,
      # saturation and lightness.
      def state
        @state ||= begin
          text = normalize(value.to_s.strip)
          h, s, l = text.start_with?("#") ? hex_to_hsl(text) : numbers(text)
          { text: text, h: h, s: s, l: l }
        end
      end

      # Hex upper-cased; hsl with its numbers rounded; anything else as given.
      def normalize(color)
        return color.upcase if color.start_with?("#")
        return color unless color.start_with?("hsl")

        h, s, l = numbers(color)
        "hsl(#{js_round(h)}, #{js_round(s)}%, #{js_round(l)}%)"
      end

      # The first three numbers in a text, 0 for any missing.
      def numbers(text)
        found = text.scan(NUMBER).map(&:to_f)
        [ 0, 1, 2 ].map { |index| found[index] || 0 }
      end

      # The original's hexToHsl: whole degrees and percents, [0, 0, 0] for
      # anything but six hex digits.
      def hex_to_hsl(hex)
        match = HEX.match(hex) or return [ 0, 0, 0 ]

        r, g, b = match.captures.map { |pair| pair.to_i(16) / 255.0 }
        max, min = [ r, g, b ].minmax.reverse
        h = s = 0.0
        l = (max + min) / 2
        if max != min
          d = max - min
          s = l > 0.5 ? d / (2 - max - min) : d / (max + min)
          h = if max == r then ((g - b) / d) + (g < b ? 6 : 0)
          elsif max == g then ((b - r) / d) + 2
          else ((r - g) / d) + 4
          end
          h /= 6
        end
        [ js_round(h * 360), js_round(s * 100), js_round(l * 100) ]
      end

      # Math.round: halves go up.
      def js_round(number) = (number + 0.5).floor

      # A number as JavaScript prints it: 35, not 35.0.
      def js_number(number) = number == number.to_i ? number.to_i.to_s : number.to_s
    end
  end
end
