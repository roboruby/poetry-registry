# frozen_string_literal: true

module Community
  module KiboUiColorPicker
    # A colour picker in one column: a saturation and lightness plane over
    # the hue, where a press sets both and a drag follows the pointer across
    # the window; beside an eye dropper, a hue slider on a rainbow track and
    # an alpha slider on a checkerboard; and under them a Select of the
    # format (HEX, RGB, CSS, HSL) with the colour in read-only fields. The
    # server renders the colour: the plane's hue, its marker where the
    # colour sits, the sliders, the fields. In the browser each change shows
    # at once and dispatches community--kibo-ui-color-picker:change with
    # { value: [r, g, b, alpha], hex } (r, g and b from 0 to 255, alpha from
    # 0 to 1); with name:, a hidden input carries the colour for a form. A
    # field on the page that names the picker's id
    # (data-kibo-ui-color-picker-for) sets the colour as it is typed in and
    # shows each colour a person picks.
    #
    # The eye dropper is Poetry's Button, the sliders Poetry's Slider over
    # the item's tracks and thumbs, the format switch Poetry's Select and the
    # fields Poetry's Input.
    #
    # Adapted from Kibo UI's color-picker (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React version
    # is a ColorPicker with seven parts a page arranges; this one renders
    # them in the arrangement of the original's example.
    #
    # @example A brand colour in a form
    #   <%= form_with model: @brand do |form| %>
    #     <%= kibo_ui_color_picker(value: @brand.color, name: "brand[color]") %>
    #   <% end %>
    # @example Half-transparent blue, shown in RGB, in a bordered box
    #   <%= kibo_ui_color_picker(value: "rgba(0, 102, 255, 0.5)", mode: "rgb",
    #                            class: "max-w-sm rounded-md border bg-background p-4 shadow-sm") %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_color_picker

      IDENTIFIER = "community--kibo-ui-color-picker"
      # The formats the Select offers, in the original's order.
      MODES = %w[hex rgb css hsl].freeze
      HEX = /\A#(\h{3,4}|\h{6}|\h{8})\z/
      FUNCTION = /\A(rgba?|hsla?)\((.*)\)\z/i

      AGENT_RULES = [
        "value: takes #RGB, #RRGGBB, #RRGGBBAA, rgb()/rgba() or hsl()/hsla(); mode: is the format shown first " \
        "(hex, rgb, css or hsl).",
        "Listen for community--kibo-ui-color-picker:change (detail { value: [r, g, b, alpha], hex }) to act on a " \
        "person's change; it fires per change, a drag's every step included.",
        "Give it name: inside a form and a hidden input submits the colour as #RRGGBB (#RRGGBBAA when it is " \
        "see-through); a field on the page with data-kibo-ui-color-picker-for: the picker's id follows it both ways."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :value, from: :hex_value
            value :hsla, from: :hsla_value
            value :mode
            value :selection_text, from: :selection_text_format
            action :slide, on: "poetry:slider:change"
            action :pick_mode, on: "poetry:select:change"
          end
        end
        on :selection do
          controller IDENTIFIER.to_sym do
            target :selection
            action :press, on: :pointerdown
            action :navigate, on: :keydown
          end
        end
        on :eye_dropper do
          controller IDENTIFIER.to_sym do
            target :eye_dropper
            action :pick, on: :click
          end
        end
        on :format do
          controller(IDENTIFIER.to_sym) { target :format }
        end
        on :field do
          controller(IDENTIFIER.to_sym) { target :field }
        end
        on :input do
          controller(IDENTIFIER.to_sym) { target :input }
        end
      end

      option :value, :string, default: "#FF0000",
                              doc: "The colour: #RGB, #RRGGBB, #RRGGBBAA, rgb()/rgba() or hsl()/hsla(). Red by " \
                                   "default, the colour the original opens on."
      option :mode, :string, default: "hex", doc: "The format the Select shows first: hex, rgb, css or hsl."
      option :name, :string, doc: "The form parameter a hidden input submits the colour as (#RRGGBB or #RRGGBBAA)."
      option :label, :string, doc: "The group's accessible name; \"Color picker\" when blank."
      option :selection_class, :string, doc: "Classes for the plane, such as its height (h-68, 272px, by default)."

      validates :mode, inclusion: { in: MODES }
      validate :value_is_a_colour

      part "kibo-ui-color-picker", "The column holding every part",
           vars: { "--kibo-ui-color-picker-hue" => "the hue the plane is drawn in, in degrees",
                   "--kibo-ui-color-picker-x" => "the marker's distance from the plane's left edge",
                   "--kibo-ui-color-picker-y" => "the marker's distance from the plane's top edge" },
           states: { "data-dragging" => "a press on the plane is being dragged" }
      part "kibo-ui-color-picker-selection", "The saturation and lightness plane over the hue: a slider by arrow keys"
      part "kibo-ui-color-picker-marker", "The plane's ring where the colour sits"
      part "kibo-ui-color-picker-eye-dropper", "The outline icon button that picks a colour from the screen"
      part "kibo-ui-color-picker-format", "One format's read-only fields; only the chosen format's is shown"
      part "kibo-ui-color-picker-percent", "The alpha field with its % sign"
      part "kibo-ui-color-picker-input", "The hidden input that carries the colour for a form, with name:"

      class << self
        # A colour's text as [hue, saturation, lightness, alpha]: degrees,
        # percents, and alpha as a whole percent. nil when it is no colour
        # this reads.
        #
        # @param text [String]
        # @return [Array<Float>, nil]
        def parse(text)
          text = text.to_s.strip
          if (match = HEX.match(text)) then from_hex(match[1])
          elsif (match = FUNCTION.match(text)) then from_function(match[1].downcase, match[2])
          end
        end

        # The original's hsl to rgb: each channel 0 to 255, not rounded.
        #
        # @return [Array<Float>]
        def hsl_to_rgb(hue, saturation, lightness)
          h = hue / 360.0
          s = saturation / 100.0
          l = lightness / 100.0
          return [ l * 255 ] * 3 if s.zero?

          t2 = l < 0.5 ? l * (1 + s) : l + s - (l * s)
          t1 = (2 * l) - t2
          [ 1, 0, -1 ].map { |third| channel(t1, t2, h + (third / 3.0)) * 255 }
        end

        # The original's rgb to hsl, in degrees and percents.
        #
        # @return [Array<Float>]
        def rgb_to_hsl(red, green, blue)
          r, g, b = [ red, green, blue ].map { |part| part / 255.0 }
          min, max = [ r, g, b ].minmax
          delta = max - min
          h = if delta.zero? then 0.0
          elsif r == max then (g - b) / delta
          elsif g == max then 2 + ((b - r) / delta)
          else 4 + ((r - g) / delta)
          end
          h = [ h * 60, 360 ].min
          h += 360 if h.negative?
          l = (min + max) / 2
          s = if delta.zero? then 0.0
          elsif l <= 0.5 then delta / (max + min)
          else delta / (2 - max - min)
          end
          [ h, s * 100, l * 100 ]
        end

        # Math.round: halves go up.
        def js_round(number) = (number + 0.5).floor

        private

        def channel(low, high, third)
          third += 1 if third.negative?
          third -= 1 if third > 1
          if 6 * third < 1 then low + ((high - low) * 6 * third)
          elsif 2 * third < 1 then high
          elsif 3 * third < 2 then low + ((high - low) * ((2.0 / 3) - third) * 6)
          else low
          end
        end

        def from_hex(digits)
          digits = digits.chars.map { |digit| digit * 2 }.join if digits.length <= 4
          red, green, blue, alpha = digits.scan(/\h\h/).map { |pair| pair.to_i(16) }
          [ *rgb_to_hsl(red, green, blue), alpha ? js_round(alpha / 255.0 * 100).to_f : 100.0 ]
        end

        def from_function(kind, inside)
          parts = inside.split(%r{[\s,/]+}).reject(&:empty?)
          return unless parts.length.between?(3, 4)

          numbers = parts.map { |part| Float(part.delete_suffix("%").delete_suffix("deg"), exception: false) }
          return if numbers.any?(&:nil?)

          alpha = alpha_of(parts[3], numbers[3])
          if kind.start_with?("rgb")
            rgb = numbers.first(3).each_with_index.map { |number, index| parts[index].end_with?("%") ? number * 2.55 : number }
            [ *rgb_to_hsl(*rgb.map { |part| part.clamp(0, 255) }), alpha ]
          else
            [ numbers[0] % 360, numbers[1].clamp(0, 100), numbers[2].clamp(0, 100), alpha ]
          end
        end

        def alpha_of(text, number)
          return 100.0 if text.nil?

          js_round((text.end_with?("%") ? number : number * 100).clamp(0, 100)).to_f
        end
      end

      # The root: a named group carrying the plane's hue and the marker's place.
      def root_attributes
        super("role" => "group", "aria-label" => label.presence || t_label(:label, "Color picker"), "style" => style_vars)
      end

      # The plane: a slider by arrow keys, its value the saturation.
      # @api private
      def selection_attributes
        element_attributes(:selection, { "class" => css(:selection, class: selection_class), "role" => "slider",
                                         "tabindex" => "0", "aria-label" => t_label(:selection, "Saturation and lightness"),
                                         "aria-valuemin" => "0", "aria-valuemax" => "100",
                                         "aria-valuenow" => self.class.js_round(saturation).to_s,
                                         "aria-valuetext" => selection_text })
      end

      # The eye dropper: Poetry's outline icon button with the pipette.
      # @api private
      def eye_dropper
        render(Poetry::Ui::Button::Component.new({ variant: :outline, size: :icon, label: t_label(:eye_dropper, "Pick a color from the screen"),
                                                   class: css(:eye_dropper), "data-slot" => "kibo-ui-color-picker-eye-dropper" }
                                                   .merge(stimulus_attributes_for(:eye_dropper)))) do
          render(Poetry::Ui::Icon::Component.new(name: :pipette))
        end
      end

      # The hue (0 to 360) or alpha (0 to 100) slider: Poetry's Slider, its
      # thumb kept inside the track as the original's.
      # @api private
      def slider(channel)
        hue = channel == :hue
        render Poetry::Ui::Slider::Component.new(
          name: "kibo_ui_color_picker_#{channel}", value: hue ? self.class.js_round(hsla[0]) : hsla[3],
          min: 0, max: hue ? 360 : 100, step: 1, thumb_alignment: :edge,
          label: hue ? t_label(:hue, "Hue") : t_label(:alpha, "Alpha"),
          value_text: hue ? nil : "#{Poetry::Ui::Slider::Component::VALUE_TOKEN}%",
          class: css(:slider), "data-kibo-ui-color-picker-channel": channel.to_s
        )
      end

      # The format Select, named for screen readers.
      # @api private
      def mode_select
        render(Poetry::Ui::Select::Component.new(value: mode, align: :center, "aria-label": t_label(:mode, "Color format"),
                                                 class: css(:mode_select), trigger_class: css(:mode_trigger))) do |select|
          MODES.each { |each_mode| select.with_item(value: each_mode, class: css(:mode_item)) { each_mode.upcase } }
        end
      end

      # A format's group: shown when it is the chosen format.
      # @api private
      def format_attributes(each_mode)
        element_attributes(:format, { "class" => css(each_mode == "css" ? :single : :joined), "data-mode" => each_mode,
                                      "hidden" => each_mode != mode })
      end

      # A format's fields: [key, value, label] for each, the alpha field last.
      # @api private
      def fields(each_mode)
        case each_mode
        when "hex" then [ [ "hex", hex, t_label(:hex, "Hex") ] ]
        when "rgb" then %w[r g b].zip(rgb.map { |part| self.class.js_round(part) }, channel_labels(:red, :green, :blue))
        when "css" then [ [ "css", css_text, t_label(:css, "CSS") ] ]
        else %w[h s l].zip(hsla.first(3).map { |part| self.class.js_round(part) }, channel_labels(:hue, :saturation, :lightness))
        end
      end

      # One read-only field: Poetry's Input, its corners squared where it
      # meets its neighbours.
      # @api private
      def field(key, text, field_label, shape)
        render Poetry::Ui::Input::Component.new(
          value: text.to_s, readonly: true, "aria-label": field_label, class: css(shape),
          "data-kibo-ui-color-picker-field": key, **stimulus_attributes_for(:field).symbolize_keys
        )
      end

      # A field's shape: alone (css), first, or between two others.
      # @api private
      def field_shape(each_mode, index)
        return :field_alone if each_mode == "css"

        index.zero? ? :field : :field_middle
      end

      # The alpha field beside a format's fields.
      # @api private
      def percent_field = field("alpha", alpha, t_label(:alpha, "Alpha"), :percent_field)

      # The hidden input, when name: is given.
      # @api private
      def input_attributes = element_attributes(:input, { "type" => "hidden", "name" => name, "value" => hex_value })

      private

      # The colour, to four decimals: the numbers the controller starts from.
      def hsla
        @hsla ||= (self.class.parse(value) || self.class.parse("#FF0000")).map do |part|
          rounded = part.round(4)
          rounded == rounded.to_i ? rounded.to_i : rounded
        end
      end

      def saturation = hsla[1]
      def alpha = self.class.js_round(hsla[3])
      def rgb = @rgb ||= self.class.hsl_to_rgb(*hsla.first(3))
      def hex = format("#%02X%02X%02X", *rgb.map { |part| self.class.js_round(part) })
      def css_text = "rgba(#{rgb.map { |part| self.class.js_round(part) }.join(", ")}, #{alpha}%)"

      # The colour as the value and the hidden input carry it: #RRGGBB, and
      # #RRGGBBAA when it is see-through.
      def hex_value
        alpha >= 100 ? hex : "#{hex}#{format("%02X", self.class.js_round(alpha / 100.0 * 255))}"
      end

      # The colour the controller starts from: [hue, saturation, lightness, alpha].
      def hsla_value = hsla

      # Where the colour sits on the plane, as fractions: the original's
      # pointer maths read backwards (saturation across, lightness falling
      # from the top's value down to black).
      def position
        @position ||= begin
          x = (saturation / 100.0).clamp(0.0, 1.0)
          top = x < 0.01 ? 100.0 : 50 + (50 * (1 - x))
          [ x, (1 - (hsla[2] / top)).clamp(0.0, 1.0) ]
        end
      end

      # The plane's hue and the marker's place, printed as the controller
      # prints them (100, not 100.0).
      def style_vars
        x, y = position.map { |part| js_number((part * 100).round(2)) }
        "--kibo-ui-color-picker-hue: #{js_number(hsla[0].round(2))}; --kibo-ui-color-picker-x: #{x}%; " \
          "--kibo-ui-color-picker-y: #{y}%"
      end

      def js_number(number) = number == number.to_i ? number.to_i.to_s : number.to_s

      # The plane's words, %{saturation} and %{lightness} standing for the
      # numbers; the controller writes them the same way.
      def selection_text_format
        t_label(:selection_text, "Saturation %{saturation}%, lightness %{lightness}%")
      end

      def selection_text
        selection_text_format.sub("%{saturation}", self.class.js_round(saturation).to_s)
                             .sub("%{lightness}", self.class.js_round(hsla[2]).to_s)
      end

      def channel_labels(*keys) = keys.map { |key| t_label(key, key.to_s.capitalize) }

      def t_label(key, default) = t("community.kibo_ui_color_picker.#{key}", default: default)

      def value_is_a_colour
        errors.add(:value, "is not a colour this reads: #{value.inspect}") if value.present? && self.class.parse(value).nil?
      end
    end
  end
end
