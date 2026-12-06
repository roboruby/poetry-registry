# frozen_string_literal: true

module Community
  module ReactAriaCssColorpicker
    # A colour picker: a button showing a swatch of the colour and a label,
    # which opens a popover holding a saturation and brightness area, a hue
    # slider and a hex field, all editing the one colour. The server renders
    # every part at the value; in the browser the picker's controller keeps
    # the area, the slider, the field and the trigger's swatch in step as
    # any of them moves, and dispatches change with the colour as #RRGGBB.
    # A block replaces the default controls (an area, hsb sliders and a hex
    # field are kept in step the same way).
    #
    # Adapted from React Aria's css-colorpicker (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. It composes the
    # react-aria-css-colorswatch, -colorarea, -colorslider and -colorfield
    # items inside poetry_popover, restyled by react-aria-css-popover.
    #
    # @example A fill colour
    #   <%= react_aria_css_colorpicker(label: "Fill color", value: "#7f007f") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_colorpicker

      HEX = /\A\s*#?(\h{3}|\h{6})\s*\z/

      AGENT_RULES = [
        "value: is the colour as #rgb or #rrggbb; label: is the text beside the swatch.",
        "Listen for community--react-aria-css-colorpicker:change; detail.value is the colour as #RRGGBB."
      ].freeze

      use_stimulus do
        on :panel do
          controller :"community--react-aria-css-colorpicker" do
            register
            value :hue, from: :hue
            value :saturation, from: :saturation
            value :brightness, from: :brightness
            value :swatch, from: :swatch_id
          end
        end
      end

      option :label, :string, doc: "The text beside the swatch on the button."
      option :value, :string, required: true, doc: "The colour, #rgb or #rrggbb; there is no default colour."
      option :open, :boolean, default: false, doc: "Server-renders the popover open."

      validate :value_must_parse

      part "react-aria-css-colorpicker", "The picker: the trigger button and its popover"
      part "react-aria-css-colorpicker-button", "The trigger: the swatch and the label"
      part "react-aria-css-colorpicker-dialog", "The popover's controls column"

      private

      def hex
        digits = value.to_s.match(HEX)[1]
        digits = digits.chars.map { _1 * 2 }.join if digits.size == 3
        "##{digits.upcase}"
      end

      # Hue (degrees), saturation and brightness (0 to 100), to two places.
      def hsb
        @hsb ||= begin
          r, g, b = hex.delete("#").scan(/../).map { _1.to_i(16) / 255.0 }
          max = [ r, g, b ].max
          delta = max - [ r, g, b ].min
          h = if delta.zero? then 0
          elsif max == r then 60 * (((g - b) / delta) % 6)
          elsif max == g then 60 * (((b - r) / delta) + 2)
          else 60 * (((r - g) / delta) + 4)
          end
          [ h.round(2), (max.zero? ? 0 : delta / max * 100).round(2), (max * 100).round(2) ]
        end
      end

      def hue = hsb[0]
      def saturation = hsb[1]
      def brightness = hsb[2]
      def hsb_value = "hsb(#{hue}, #{saturation}%, #{brightness}%)"

      def swatch_id = @swatch_id ||= "#{poetry_instance_id('react-aria-css-colorpicker')}-swatch"

      def dialog_label = label.presence || t("community.react_aria_css_colorpicker.label", default: "Color picker")

      def popover
        Poetry::Ui::Popover::Component.new(align: :start, open:, label: dialog_label,
                                           content_class: "react-aria-css-popover #{css(:popover)}")
      end

      # No label: the swatch names the colour in words ("cyan blue"), as the
      # original's does, and the trigger reads that name before its label.
      def swatch
        Community::ReactAriaCssColorswatch::Component.new(color: hex, id: swatch_id)
      end

      def panel_attributes = { class: css(:dialog), data: { slot: "react-aria-css-colorpicker-dialog" }, **stimulus_attributes_for(:panel) }

      def value_must_parse
        return if value.to_s.match?(HEX)

        errors.add(:value, "must be #rgb or #rrggbb")
      end
    end
  end
end
